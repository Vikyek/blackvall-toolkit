# Agent & Developer Rules for blackvall-toolkit

- **Submodules**: This repository tracks `toon-mcp` and `vorchestrator` as git submodules; initialize with `git submodule update --init --recursive`.
- **Packaging & Docs Sync**: Keep `PKGBUILD`, `.SRCINFO` (`makepkg --printsrcinfo > .SRCINFO`), `Makefile`, `install.sh`, and `README.md` aligned when adding or updating ecosystem tools.
- **Build Artifacts**: Never commit `__pycache__/`, `.env`, or generated build artifacts.
