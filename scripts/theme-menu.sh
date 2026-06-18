#!/usr/bin/env bash
set -euo pipefail

STATE_FILE="${XDG_CACHE_HOME:-$HOME/.cache}/themed/state.json"
MODE=$(jq -r '.mode' "$STATE_FILE" 2>/dev/null || echo "unknown")
CURRENT=$(jq -r '.current' "$STATE_FILE" 2>/dev/null || echo "unknown")

OPTIONS="☀️ Light Mode\n🌙 Dark Mode\n🔄 Auto (Sunset-1h)\n⚙️ Manual Setup"
STATUS_MSG="Current Mode: $MODE | Active: $CURRENT"

CHOICE=$(echo -e "$OPTIONS" | rofi -dmenu -p "Theme Engine" -mesg "$STATUS_MSG" -i)

if [[ -z "$CHOICE" ]]; then
    exit 0
fi

CTL="$HOME/.local/bin/theme-ctl"

case "$CHOICE" in
    *Light*) "$CTL" set light ;;
    *Dark*)  "$CTL" set dark ;;
    *Auto*)  "$CTL" set auto ;;
    *Manual*)
        LIGHT_TIME=$(rofi -dmenu -p "Enter Light Start Time (HH:MM) - ")
        if [[ -z "$LIGHT_TIME" ]]; then exit 0; fi

        DARK_TIME=$(rofi -dmenu -p "Enter Dark Start Time (HH:MM) - ")
        if [[ -z "$DARK_TIME" ]]; then exit 0; fi

        "$CTL" manual "$LIGHT_TIME" "$DARK_TIME"
        ;;
    *)
        exit 0
        ;;
esac