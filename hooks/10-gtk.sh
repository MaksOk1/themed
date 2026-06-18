#!/usr/bin/env bash
set -euo pipefail

THEME="${1:-}"

if [[ -z "$THEME" ]]; then
    echo "Usage: $0 {dark|light}" >&2
    exit 1
fi

if [[ "$THEME" == "dark" ]]; then
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
    gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-dark' # or your favored dark theme
elif [[ "$THEME" == "light" ]]; then
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-light'
    gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita'
else
    echo "Unknown theme mode: $THEME. Use 'dark' or 'light'." >&2
    exit 1
fi