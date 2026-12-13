#!/usr/bin/env bash
# Clipboard Manager. This script uses cliphist, wofi, and wl-copy.

# Actions:
# Enter              copy the selected entry
# CTRL Del, Enter    delete the selected entry
# ALT Del, Enter     wipe clipboard history
# (wofi custom keys only set the exit code, hence the Enter to validate;
#  Escape cancels)

# Toggle: close wofi if it is already open
pkill wofi && exit

while true; do
    # One line per entry: 107 characters fit in the window width,
    # minus the 5 taken by the entry number
    mapfile -t entries < <(cliphist -preview-width 102 list)
    [ "${#entries[@]}" -eq 0 ] && exit

    # Number the entries in place of the cliphist ids, and get back the
    # line number of the selection
    index=$(
        for i in "${!entries[@]}"; do
            printf '%3d  %s\n' "$((i + 1))" "${entries[i]#*$'\t'}"
        done | wofi --show dmenu \
            --prompt "Clipboard..." \
            --style "$HOME/.config/wofi/clipboard.css" \
            --width 1150 --height 70% \
            -D dmenu-print_line_num=true \
            -D no_custom_entry=true \
            -D allow_images=false \
            -D use_search_box=false \
            -D key_custom_0=Ctrl-Delete \
            -D key_custom_1=Alt-Delete
    )
    status=$?

    [[ "$index" =~ ^[0-9]+$ ]] || exit
    entry="${entries[$index]}"

    case "$status" in
        0)
            cliphist decode <<<"$entry" | wl-copy
            exit
            ;;
        10)
            cliphist delete <<<"$entry"
            ;;
        11)
            cliphist wipe
            exit
            ;;
        *)
            exit
            ;;
    esac
done
