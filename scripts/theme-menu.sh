#!/usr/bin/env bash
set -euo pipefail

STATE_FILE="${XDG_CACHE_HOME:-$HOME/.cache}/themed/state.json"
MODE=$(jq -r '.mode' "$STATE_FILE" 2>/dev/null || echo "unknown")
CURRENT=$(jq -r '.current' "$STATE_FILE" 2>/dev/null || echo "unknown")

OPTIONS="☀️ Light Mode\n🌙 Dark Mode\n🔄 Auto (Sunset-1h)\n⚙️ Manual Setup\nStatus: [Mode: $MODE | Active: $CURRENT]"

CHOICE=$(echo -e "$OPTIONS" | rofi -dmenu -p "Theme Engine" -i)

case "$CHOICE" in
    *Light*) theme-ctl set light ;;
    *Dark*)  theme-ctl set dark ;;
    *Auto*)  theme-ctl set auto ;;
    *Manual*)
        LIGHT_TIME=$(rofi -dmenu -p "Enter Light Start Time (HH:MM):")
        [[ -z "$LIGHT_TIME" ]] && exit 0
        DARK_TIME=$(rofi -dmenu -p "Enter Dark Start Time (HH:MM):")
        [[ -z "$DARK_TIME" ]] && exit 0
        theme-ctl manual "$LIGHT_TIME" "$DARK_TIME"
        ;;
esac