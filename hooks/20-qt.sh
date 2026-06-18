#!/usr/bin/env bash
THEME=$1
# Example if using Kvantum for both Qt5/Qt6 unified styling
if [ "$THEME" = "dark" ]; then
    kvantummanager --set "KvFlatDark"
else
    kvantummanager --set "KvFlatLight"
fi