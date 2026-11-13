#!/bin/bash

# Dependencies: cliphist, wl-copy, rofi, notify-send, a terminal emulator (e.g., foot)

# Path to the style-1 theme
ROFI_THEME="$HOME/.config/rofi/themes/style-1.rasi"

# Show clipboard history with "Clear All" at the top
CLEAR="[CLEAR] wipe history"
CLIP=(-theme "$ROFI_THEME" -theme-str 'textbox-prompt-colon {str: "[CLIP]";}')
SELECTION=$(printf "%s\n%s" "$CLEAR" "$(cliphist list)" | rofi -dmenu -i -p "history" -selected-row 1 "${CLIP[@]}")

# Exit if nothing selected
[ -z "$SELECTION" ] && exit 0

# If user selects "Clear All", confirm it
if [[ "$SELECTION" == "$CLEAR" ]]; then
    CONFIRM=$(printf "[NO]\n[YES]" | rofi -dmenu -i -p "wipe history?" "${CLIP[@]}")
    [[ "$CONFIRM" == "[YES]" ]] && {
        cliphist wipe
        notify-send "cliphist" "Clipboard history wiped"
    }
    exit 0
fi

# Ask what to do with the selected entry
ACTION=$(printf "[COPY]\n[DELETE]\n[EDIT]" | rofi -dmenu -i -p "selected" "${CLIP[@]}")

case "$ACTION" in
  "[COPY]")
    echo "$SELECTION" | cliphist decode | wl-copy
    notify-send "cliphist" "Copied to clipboard"
    ;;
  "[DELETE]")
    echo "$SELECTION" | cliphist delete
    notify-send "cliphist" "Deleted from history"
    ;;
  "[EDIT]")
    TMPFILE=$(mktemp)
    echo "$SELECTION" | cliphist decode > "$TMPFILE"
    kitty --class clipboard-edit -e nvim "$TMPFILE"
    wl-copy < "$TMPFILE"
    echo "$SELECTION" | cliphist delete
    rm "$TMPFILE"
    notify-send "cliphist" "Edited, copied, and original deleted"
    ;;
esac
