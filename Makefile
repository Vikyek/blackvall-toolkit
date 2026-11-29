PREFIX ?= /usr
DESTDIR ?=

.PHONY: all submodules install

all: submodules

submodules:
	@if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then \
		echo "Initializing submodules..."; \
		git submodule update --init --recursive || echo "Submodule update failed, continuing..."; \
	else \
		echo "Not a git repository. Skipping submodule initialization."; \
	fi

install: submodules
	install -dm755 $(DESTDIR)$(PREFIX)/share/blackvall-toolkit
	cp -a toon-mcp vorchestrator $(DESTDIR)$(PREFIX)/share/blackvall-toolkit/ 2>/dev/null || true
	install -Dm755 install.sh $(DESTDIR)$(PREFIX)/share/blackvall-toolkit/install.sh
	install -dm755 $(DESTDIR)$(PREFIX)/bin
	ln -sf ../share/blackvall-toolkit/install.sh $(DESTDIR)$(PREFIX)/bin/blackvall-setup
	install -Dm644 README.md $(DESTDIR)$(PREFIX)/share/doc/blackvall-toolkit/README.md
	install -Dm644 LICENSE $(DESTDIR)$(PREFIX)/share/licenses/blackvall-toolkit/LICENSE
