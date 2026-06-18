#!/usr/bin/env bash
THEME=$1
# Dispatch clean real-time adjustments directly to Hyprland borders/decorations
if [ "$THEME" = "dark" ]; then
    hyprctl keyword general:col.active_border "rgba(ff79c6ee) rgba(8be9fded) 45deg"
else
    hyprctl keyword general:col.active_border "rgba(50fa7bee) rgba(ffb86cee) 45deg"
fi