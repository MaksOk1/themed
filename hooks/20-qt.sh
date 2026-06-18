#!/usr/bin/env bash
set -euo pipefail

THEME="${1:-}"

if [[ -z "$THEME" ]]; then
    echo "Usage: $0 {dark|light}" >&2
    exit 1
fi

# Example if using Kvantum for both Qt5/Qt6 unified styling
if [[ "$THEME" == "dark" ]]; then
    kvantummanager --set "KvFlatDark" >/dev/null 2>&1
elif [[ "$THEME" == "light" ]]; then
    kvantummanager --set "KvFlatLight" >/dev/null 2>&1
else
    echo "Unknown theme: $THEME" >&2
    exit 1
fi