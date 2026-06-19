PREFIX ?= $(HOME)/.local
CONF_DIR = $(HOME)/.config/themed
CACHE_DIR = $(HOME)/.cache/themed

install:
	@echo "Installing binaries to $(PREFIX)/bin..."
	install -Dm755 src/themed.py $(PREFIX)/bin/themed
	install -Dm755 src/theme-ctl $(PREFIX)/bin/theme-ctl
	install -Dm755 scripts/theme-menu.sh $(PREFIX)/bin/theme-menu
	install -Dm755 scripts/waybar-theme.sh $(PREFIX)/bin/waybar-theme

	@echo "Configuring Hooks..."
	mkdir -vp $(CONF_DIR)/hooks.d
	cp -n hooks/* $(CONF_DIR)/hooks.d/ || true
	[ -d "$(CONF_DIR)/hooks.d" ] && [ "$$(ls -A $(CONF_DIR)/hooks.d 2>/dev/null)" ] && chmod +x $(CONF_DIR)/hooks.d/* || true

	@echo "Setting up Systemd User Unit..."
	mkdir -vp $(HOME)/.config/systemd/user
	install -Dm644 config/themed.service $(HOME)/.config/systemd/user/themed.service
	systemctl --user daemon-reload
	@echo "Installation complete. Enable using: systemctl --user enable --now themed.service"

uninstall:
	systemctl --user disable --now themed.service  || true
	rm -f $(PREFIX)/bin/themed
	rm -f $(PREFIX)/bin/theme-ctl
	rm -f $(PREFIX)/bin/theme-menu
	rm -f $(PREFIX)/bin/waybar-theme
	rm -rf $(CACHE_DIR)
	rm -f $(HOME)/.config/systemd/user/themed.service
	systemctl --user daemon-reload