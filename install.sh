#!/usr/bin/env bash
set -euo pipefail

# Idempotent setup script for the full Antigravity (AGY) & Blackvall Toolkit environment.
# Installs and wires:
#   - ~/.gemini/{GEMINI.md,hooks.json,mcp_config.json} symlinks (if ~/.gemini/config exists)
#   - tokless + rtk + codegraph + context-mode + projectmem
#   - toon-mcp (~/.local/share/toon-venv + toon-mcp-server + toon-wrap)
#   - agy-input-wrap + ~/.local/bin/agy PTY wrapper

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="${HOME}/.local/bin"
PROJECTS_DIR="${HOME}/Projects"
FNM_DEFAULT_BIN="${HOME}/.local/share/fnm/aliases/default/bin"

SKIP_TOKLESS=0
SKIP_TOON=0
SKIP_AGY_WRAP=0
DRY_RUN=0

usage() {
    cat <<EOF
Usage: $(basename "$0") [OPTIONS]

Set up the full Antigravity (AGY) & Blackvall Toolkit user environment.

Options:
  --skip-tokless    Skip installing/wiring tokless, rtk, codegraph, context-mode, projectmem
  --skip-toon       Skip installing toon-mcp virtualenv and binaries
  --skip-agy-wrap   Skip installing agy-input-wrap and ~/.local/bin/agy wrapper
  --dry-run         Print planned actions without modifying the system
  -h, --help        Show this help message and exit
EOF
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        --skip-tokless)  SKIP_TOKLESS=1; shift ;;
        --skip-toon)     SKIP_TOON=1; shift ;;
        --skip-agy-wrap) SKIP_AGY_WRAP=1; shift ;;
        --dry-run)       DRY_RUN=1; shift ;;
        -h|--help)       usage; exit 0 ;;
        *)
            echo "Unknown option: $1" >&2
            usage >&2
            exit 2
            ;;
    esac
done

log()  { printf '\033[36m[blackvall]\033[0m %s\n' "$*"; }
ok()   { printf '\033[32m✔\033[0m %s\n' "$*"; }
warn() { printf '\033[33m!\033[0m %s\n' "$*" >&2; }

run_cmd() {
    if [ "$DRY_RUN" -eq 1 ]; then
        printf '[dry-run] %s\n' "$*"
    else
        "$@"
    fi
}

mkdir -p "$BIN_DIR"

# Prefer persistent fnm default bin over ephemeral multishell paths
if [ -d "$FNM_DEFAULT_BIN" ]; then
    export PATH="${FNM_DEFAULT_BIN}:${BIN_DIR}:${PATH}"
else
    export PATH="${BIN_DIR}:${PATH}"
fi

# 1. Wire ~/.gemini symlinks to ~/.gemini/config (agv-syncvault) if present
if [ -d "${HOME}/.gemini/config" ]; then
    log "Wiring ~/.gemini symlinks to ~/.gemini/config..."
    for f in GEMINI.md hooks.json mcp_config.json; do
        if [ -f "${HOME}/.gemini/config/${f}" ]; then
            run_cmd ln -sf "${HOME}/.gemini/config/${f}" "${HOME}/.gemini/${f}"
        fi
    done
    ok "~/.gemini symlinks verified."
fi

# 2. Install tokless + managed tools (rtk, codegraph, context-mode, projectmem)
if [ "$SKIP_TOKLESS" -eq 0 ]; then
    case "$(uname -s)" in
        Linux*)  os="linux" ;;
        Darwin*) os="darwin" ;;
        *) warn "Unsupported OS for tokless: $(uname -s)"; os="" ;;
    esac
    case "$(uname -m)" in
        x86_64|amd64)  arch="x64" ;;
        arm64|aarch64) arch="arm64" ;;
        *) warn "Unsupported arch for tokless: $(uname -m)"; arch="" ;;
    esac

    if [ -n "$os" ] && [ -n "$arch" ]; then
        log "Installing tokless (${os}-${arch})..."
        if [ "$DRY_RUN" -eq 0 ]; then
            tmp="$(mktemp)"
            trap 'rm -f "$tmp"' EXIT
            curl -fSL --progress-bar -o "$tmp" \
                "https://github.com/HoangP8/tokless/releases/latest/download/tokless-${os}-${arch}"
            install -m 0755 "$tmp" "${BIN_DIR}/tokless"
            rm -f "$tmp"

            data_dir="${HOME}/.local/share/tokless"
            mkdir -p "$data_dir"
            printf '{"method":"blackvall-toolkit","path":"%s","version":"%s","at":"%s"}\n' \
                "${BIN_DIR}/tokless" \
                "$("${BIN_DIR}/tokless" --version 2>/dev/null || echo unknown)" \
                "$(date -u +%Y-%m-%dT%H:%M:%SZ)" > "${data_dir}/install.json"

            # Wire Antigravity tools; preserve synced agv-syncvault configs afterward
            "${BIN_DIR}/tokless" --agents antigravity --tools rtk,codegraph,context-mode,projectmem --no-autostart || true
            if [ -d "${HOME}/.gemini/config/.git" ]; then
                git -C "${HOME}/.gemini/config" checkout -- GEMINI.md hooks.json mcp_config.json 2>/dev/null || true
                rm -f "${HOME}/.gemini/config"/.tokless-write-*
            fi

            # Verify rtk executes on this CPU (prebuilt musl binaries may SIGILL on older CPUs)
            if [ ! -x "${BIN_DIR}/rtk" ] || ! "${BIN_DIR}/rtk" --version >/dev/null 2>&1; then
                if command -v cargo >/dev/null 2>&1; then
                    warn "Prebuilt rtk failed or missing; building rtk from source via cargo..."
                    cargo install --git https://github.com/rtk-ai/rtk rtk --root "${HOME}/.local" --force
                else
                    warn "rtk binary incompatible and cargo not found; install rust/cargo and run: cargo install --git https://github.com/rtk-ai/rtk rtk --root ~/.local"
                fi
            fi

            # Ensure persistent wrappers for codegraph and context-mode in ~/.local/bin
            node_bin=""
            node_root=""
            if [ -x "${FNM_DEFAULT_BIN}/node" ]; then
                node_bin="${FNM_DEFAULT_BIN}/node"
                node_root="${HOME}/.local/share/fnm/aliases/default/lib/node_modules"
            elif command -v node >/dev/null 2>&1; then
                node_bin="$(command -v node)"
                node_root="$(npm root -g 2>/dev/null || true)"
            fi

            if [ -n "$node_bin" ] && [ -n "$node_root" ]; then
                if [ -f "${node_root}/@colbymchenry/codegraph/npm-shim.js" ]; then
                    cat > "${BIN_DIR}/codegraph" <<WRAP
#!/bin/sh
exec "${node_bin}" "${node_root}/@colbymchenry/codegraph/npm-shim.js" "\$@"
WRAP
                    chmod +x "${BIN_DIR}/codegraph"
                fi
                if [ -f "${node_root}/context-mode/cli.mjs" ]; then
                    cat > "${BIN_DIR}/context-mode" <<WRAP
#!/bin/sh
exec "${node_bin}" "${node_root}/context-mode/cli.mjs" "\$@"
WRAP
                    chmod +x "${BIN_DIR}/context-mode"
                fi
            fi
        else
            printf '[dry-run] install tokless + rtk + codegraph + context-mode + projectmem\n'
        fi
        ok "tokless & tools configured."
    fi
fi

# 3. Install toon-mcp (~/.local/share/toon-venv + symlinks)
if [ "$SKIP_TOON" -eq 0 ]; then
    toon_dir=""
    if [ -f "${SCRIPT_DIR}/toon-mcp/install.sh" ]; then
        toon_dir="${SCRIPT_DIR}/toon-mcp"
    elif [ -f "${PROJECTS_DIR}/toon-mcp/install.sh" ]; then
        toon_dir="${PROJECTS_DIR}/toon-mcp"
    elif [ "$DRY_RUN" -eq 0 ]; then
        mkdir -p "$PROJECTS_DIR"
        git clone https://github.com/Vikyek/toon-mcp "${PROJECTS_DIR}/toon-mcp"
        toon_dir="${PROJECTS_DIR}/toon-mcp"
    fi

    if [ -n "$toon_dir" ]; then
        log "Installing toon-mcp from ${toon_dir}..."
        run_cmd "${toon_dir}/install.sh" --symlink
        ok "toon-mcp installed."
    else
        printf '[dry-run] clone and install toon-mcp\n'
    fi
fi

# 4. Install agy-input-wrap and ~/.local/bin/agy wrapper
if [ "$SKIP_AGY_WRAP" -eq 0 ]; then
    wrap_dir=""
    if [ -f "${PROJECTS_DIR}/agy-input-wrap/install.sh" ]; then
        wrap_dir="${PROJECTS_DIR}/agy-input-wrap"
    elif [ "$DRY_RUN" -eq 0 ]; then
        mkdir -p "$PROJECTS_DIR"
        git clone https://github.com/Vikyek/agy-input-wrap "${PROJECTS_DIR}/agy-input-wrap"
        wrap_dir="${PROJECTS_DIR}/agy-input-wrap"
    fi

    if [ -n "$wrap_dir" ]; then
        log "Installing agy-input-wrap from ${wrap_dir}..."
        run_cmd "${wrap_dir}/install.sh"
        ok "agy-input-wrap installed."
    else
        printf '[dry-run] clone and install agy-input-wrap\n'
    fi

    if [ -x /usr/bin/agy ] && [ ! -e "${BIN_DIR}/agy" ]; then
        log "Creating ${BIN_DIR}/agy PTY wrapper..."
        if [ "$DRY_RUN" -eq 0 ]; then
            cat > "${BIN_DIR}/agy" <<'AGYEOF'
#!/usr/bin/env bash
# Wrapper hook to unlock the vault (Goldwarden) and apply PTY input/TOON wrappers before executing agy.

if command -v goldwarden >/dev/null 2>&1; then
    if goldwarden vault status 2>/dev/null | jq -e '.locked' >/dev/null 2>&1; then
        if [ -t 0 ]; then
            echo "🔒 Goldwarden vault is locked. Unlocking before starting Antigravity..."
            goldwarden vault unlock
        else
            echo "⚠️ Goldwarden vault is locked, but the session is non-interactive. Please unlock it manually using 'goldwarden vault unlock'." >&2
        fi
    fi
fi

use_toon_wrap=1
if [ ! -t 0 ] || [ ! -t 1 ] || [ "${TOON_WRAP_DISABLE:-0}" = "1" ] || [ ! -x "$HOME/.local/share/toon-venv/bin/toon-wrap" ]; then
    use_toon_wrap=0
else
    for arg in "$@"; do
        case "$arg" in
            -p|--print|--prompt|--prompt=*|--print=*|-h|--help|--version|\
            help|mcp|plugin|plugins|agent|agents|models|changelog|update|install|mic-serve|remote-control)
                use_toon_wrap=0
                break
                ;;
        esac
    done
fi

use_input_wrap=1
if [ ! -t 0 ] || [ ! -t 1 ] || [ "${AGY_INPUT_WRAP_DISABLE:-0}" = "1" ] || [ ! -x "$HOME/.local/bin/agy-input-wrap" ]; then
    use_input_wrap=0
else
    for arg in "$@"; do
        case "$arg" in
            -p|--print|--prompt|--prompt=*|--print=*|-h|--help|--version|\
            help|mcp|plugin|plugins|agent|agents|models|changelog|update|install|mic-serve|remote-control)
                use_input_wrap=0
                break
                ;;
        esac
    done
fi

if [ "$use_input_wrap" -eq 1 ]; then
    exec "$HOME/.local/bin/agy-input-wrap" /usr/bin/agy "$@"
elif [ "$use_toon_wrap" -eq 1 ]; then
    exec "$HOME/.local/share/toon-venv/bin/toon-wrap" -- /usr/bin/agy "$@"
fi

exec /usr/bin/agy "$@"
AGYEOF
            chmod +x "${BIN_DIR}/agy"
        fi
        ok "${BIN_DIR}/agy created."
    fi
fi

ok "Blackvall Toolkit / AGY environment setup complete."
