# 🧰 Blackvall Toolkit

A curated collection of AI tools, middleware, MCP servers, plugins, models, and multi-agent systems designed and maintained by [Vikyek](https://github.com/Vikyek).

---

## 📦 Core Ecosystem Projects

| Project | Description | Role / Interface | Repository |
| :--- | :--- | :--- | :--- |
| **`tokless`** | Unified token-saving middleware manager (`rtk` CLI filter, `codegraph`, `context-mode`, `projectmem`, `headroom`). | Middleware / CLI / Hooks | [`HoangP8/tokless`](https://github.com/HoangP8/tokless) |
| **`toon-mcp`** | Pure Python FastMCP server & CLI paste wrapper for **Token-Optimized Object Notation (TOON)** JSON context compression (35%–60% savings). | FastMCP Daemon / PTY Interceptor | [`Vikyek/toon-mcp`](https://github.com/Vikyek/toon-mcp) |
| **`vorchestrator`** | Token-efficient multi-agent quota balancer, dynamic MCP tool schema pruner, and self-scaling orchestrator. | Orchestration Engine / CLI | [`Vikyek/vorchestrator`](https://github.com/Vikyek/vorchestrator) |
| **`agy-input-wrap`** | High-performance PTY terminal interceptor and prompt optimizer for AI coding CLIs (AGY, Claude Code, Codex, Aider). | CLI PTY Wrapper | [`Vikyek/agy-input-wrap`](https://github.com/Vikyek/agy-input-wrap) |
| **`destructive-action-guard`** | Pre-execution safety gate calculating blast-radius with typed confirmation before high-risk commands. | Security Gate / Skill | [`Vikyek/destructive-action-guard`](https://github.com/Vikyek/destructive-action-guard) |
| **`paru-wrapper`** | Feature-rich wrapper around `paru` AUR helper adding Snapper snapshots, rebuild detection, and safety hooks. | System & AUR Maintenance | [`Vikyek/paru-wrapper`](https://github.com/Vikyek/paru-wrapper) |
| **`vlfstatus`** | Blazing-fast, ultra-lightweight status bar script for dwmblocks, i3blocks, waybar, and polybar. | System Telemetry | [`Vikyek/vlfstatus`](https://github.com/Vikyek/vlfstatus) |

---

## 🚀 Full AGY Environment Setup

Run the bundled setup script (or `blackvall-setup` when installed via the Arch package) to install and wire `tokless` (`rtk`, `codegraph`, `context-mode`, `projectmem`), `toon-mcp` (`~/.local/share/toon-venv`), `agy-input-wrap`, and `~/.gemini/` symlinks:

```bash
./install.sh
```

> **Note on JSON vs. TOON Data Flow**: MCP servers (`codegraph`, `context-mode`, `projectmem`) and AGY hooks (`tokless rtk-hook`, `tokless projectmem-hook`) communicate directly via standard **JSON / JSON-RPC 2.0**. They do **not** automatically proxy through `toon-mcp`. `toon-mcp` is an explicit FastMCP server (`convert_to_toon` / `convert_to_json`) invoked by the agent on demand, while `toon-wrap` / `agy-input-wrap` transparently compress pasted JSON in interactive terminal PTY sessions.

---

## 🎛️ Submodule Management

This repository tracks core satellite tools as git submodules:

```bash
# Clone the complete toolkit with all submodules:
git clone --recurse-submodules https://github.com/Vikyek/blackvall-toolkit.git

# Or update submodules in an existing checkout:
git submodule update --init --recursive
```

---

## 💖 Patronage & Support

- **Polar.sh:** [polar.sh/vikyek](https://polar.sh/vikyek)
- **GitHub Sponsors:** [github.com/sponsors/Vikyek](https://github.com/sponsors/Vikyek)

---

## 📄 License

MIT © [Vitalii Kuzhdin (Vikyek)](https://github.com/Vikyek)
