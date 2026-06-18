PREFIX ?= $(HOME)/.local
CONF_DIR = $(HOME)/.config/themed
CACHE_DIR = $(HOME)/.cache/themed

install:
	@echo "Installing binaries to $(PREFIX)/bin..."
	install -Dm755 src/themed.py $(PREFIX)/bin/themed
	install -Dm755 src/theme-ctl $(PREFIX)/bin/theme-ctl
	install -Dm755 scripts/theme-menu.sh $(PREFIX)/bin/theme-menu

	@echo "Configuring Hooks..."
	mkdir -vp $(CONF_DIR)/hooks.d
	cp -n hooks/* $(CONF_DIR)/hooks.d/ || true
	chmod +x $(CONF_DIR)/hooks.d/*

	@echo "Setting up Systemd User Unit..."
	mkdir -vp $(HOME)/.config/systemd/user
	install -Dm644 config/themed.service $(HOME)/.config/systemd/user/themed.service
	systemctl --user daemon-reload
	@echo "Installation complete. Enable using: systemctl --user enable --now themed.service"

uninstall:
	systemctl --user disable --now themed.service
	rm -f $(PREFIX)/bin/themed
	rm -f $(PREFIX)/bin/theme-ctl
	rm -f $(PREFIX)/bin/theme-menu
	rm -rf $(CACHE_DIR)
	rm -f $(HOME)/.config/systemd/user/themed.service
	systemctl --user daemon-reload