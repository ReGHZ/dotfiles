#!/bin/bash

dir="$HOME/.config/rofi/themes"
theme='style-1'

chosen=$(printf "[STICKY] sticky note\n" | rofi -dmenu -p "notes" -theme "${dir}/${theme}.rasi" \
	-theme-str 'textbox-prompt-colon {str: "[NOTE]";}' -theme-str 'listview {lines: 1;}')

case "$chosen" in
    "[STICKY] sticky note")
        ~/.config/rofi/scripts/sticky-note.sh
        ;;
esac
