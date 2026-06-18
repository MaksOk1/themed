PREFIX ?= /usr/local
CONF_DIR = $(HOME)/.config/themed
CACHE_DIR = $(HOME)/.cache/themed

install:
	@echo "Installing binaries..."
	install -Dm755 src/themed.py $(DESTDIR)$(PREFIX)/bin/themed
	install -Dm755 src/theme-ctl $(DESTDIR)$(PREFIX)/bin/theme-ctl
	install -Dm755 scripts/theme-menu.sh $(DESTDIR)$(PREFIX)/bin/theme-menu

	@echo "Configuring Hooks..."
	mkdir -p $(CONF_DIR)/hooks.d
	cp -n hooks/* $(CONF_DIR)/hooks.d/ || true
	chmod +x $(CONF_DIR)/hooks.d/*

	@echo "Setting up Systemd User Unit..."
	install -Dm644 config/themed.service $(HOME)/.config/systemd/user/themed.service
	systemctl --user daemon-reload
	@echo "Installation complete. Enable using: systemctl --user enable --now themed.service"

uninstall:
	rm -f $(DESTDIR)$(PREFIX)/bin/themed
	rm -f $(DESTDIR)$(PREFIX)/bin/theme-ctl
	rm -f $(DESTDIR)$(PREFIX)/bin/theme-menu
	rm -f $(HOME)/.config/systemd/user/themed.service
	systemctl --user daemon-reload