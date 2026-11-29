# Maintainer: Vikyek <https://github.com/Vikyek>
pkgname=blackvall-toolkit
pkgver=1.0.4
pkgrel=1
pkgdesc="Vikyek's Blackvall Toolkit — Curated collection of AI tools, middleware, MCP servers, plugins, and multi-agent systems"
arch=('any')
url="https://github.com/Vikyek/blackvall-toolkit"
license=('MIT')
depends=('python' 'bash' 'curl' 'git')
makedepends=('git')
optdepends=(
    'tokless: Unified token-saving middleware manager (rtk, codegraph, context-mode, projectmem, headroom)'
    'toon-mcp: TOON-format token optimization FastMCP server'
    'vorchestrator: Token-efficient multi-agent quota balancer and orchestrator'
    'agy-input-wrap: PTY terminal prompt optimizer and slash command sequencer'
    'destructive-action-guard: Pre-execution blast-radius safety gate'
    'paru-wrapper: System maintenance and AUR helper wrapper with Snapper hooks'
    'vlfstatus: Blazing-fast status bar generator'
    'nodejs: Required for codegraph and context-mode MCP servers'
    'uv: Required for projectmem (pjm-mcp) and AGY Python tools'
    'rust: Required to compile rtk from source if prebuilt musl binary is unsupported'
)
source=("git+https://github.com/Vikyek/blackvall-toolkit.git#tag=v$pkgver"
        "toon-mcp::git+https://github.com/Vikyek/toon-mcp.git#branch=main"
        "vorchestrator::git+https://github.com/Vikyek/vorchestrator.git#branch=main")
sha256sums=('SKIP' 'SKIP' 'SKIP')

prepare() {
    cd "$pkgname"
    git submodule init
    git config submodule.toon-mcp.url "$srcdir/toon-mcp"
    git config submodule.vorchestrator.url "$srcdir/vorchestrator"
    git -c protocol.file.allow=always submodule update
}

package() {
    cd "$pkgname"
    export GIT_CEILING_DIRECTORIES="$srcdir"
    make install DESTDIR="$pkgdir" PREFIX=/usr 2>/dev/null || true
    install -Dm644 LICENSE "$pkgdir/usr/share/licenses/$pkgname/LICENSE"
}
