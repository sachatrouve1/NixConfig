#!/usr/bin/env bash

STATE_FILE="/tmp/hyprsunset_state"
TEMP_LOW=3500
TEMP_HIGH=6000
ICON_LOW="󰌶"
ICON_HIGH="󰌵"

current_temp() {
    if [[ -f "$STATE_FILE" ]]; then
        cat "$STATE_FILE"
    else
        echo "$TEMP_HIGH"
    fi
}

get_icon() {
    if [[ "$(current_temp)" -eq "$TEMP_LOW" ]]; then
        echo "$ICON_LOW"
    else
        echo "$ICON_HIGH"
    fi
}

toggle_temp() {
    if [[ "$(current_temp)" -eq "$TEMP_LOW" ]]; then
        NEW_TEMP=$TEMP_HIGH
    else
        NEW_TEMP=$TEMP_LOW
    fi

    echo "$NEW_TEMP" > "$STATE_FILE"
    pkill -9 hyprsunset 2>/dev/null
    hyprsunset -t "$NEW_TEMP" > /dev/null 2>&1 & disown
}

# Gestion des arguments
case "$1" in
    --get)
        get_icon
        ;;
    --toggle)
        toggle_temp
        ;;
    *)
        echo "Usage: $0 [--get|--toggle]"
        ;;
esac
