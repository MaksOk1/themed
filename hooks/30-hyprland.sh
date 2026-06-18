#!/usr/bin/env bash
set -euo pipefail

THEME=${1:-}

if [[ -z "$THEME" ]]; then
    echo "Usage: $0 {dark|light}" >&2
    exit 1
fi

# Dispatch clean real-time adjustments directly to Hyprland borders/decorations
if [[ "$THEME" == "dark" ]]; then
    hyprctl keyword general:col.active_border "rgba(ff79c6ee) rgba(8be9fded) 45deg" >/dev/null
elif [[ "$THEME" == "light" ]]; then
    hyprctl keyword general:col.active_border "rgba(50fa7bee) rgba(ffb86cee) 45deg" >/dev/null
else
    echo "Unknown theme mode: $THEME" >&2
    exit 1
fi