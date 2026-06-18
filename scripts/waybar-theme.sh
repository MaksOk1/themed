#!/usr/bin/env bash
STATE_FILE="$HOME/.cache/themed/state.json"

if [[ -r "$STATE_FILE" ]]; then
    # Формуємо чистий JSON для Waybar без проблем з екрануванням
    jq --compact-output '{text: (.mode | ascii_downcase), tooltip: ("Current theme: " + .current)}' "$STATE_FILE" 2>/dev/null || echo '{"text":"ERR"}'
else
    echo '{"text":"offline"}'
fi
