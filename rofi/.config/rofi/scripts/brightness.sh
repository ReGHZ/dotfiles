#!/usr/bin/env bash
# Brightness popup (click on waybar BRI:). Pick a level directly; the level
# closest to the current brightness is marked. Scroll on the module = 1% steps.

THEME="$HOME/.config/rofi/themes/popup.rasi"
BAR="$HOME/.config/waybar/scripts/braille_bar.sh"
LEVELS=(10 30 50 70 100)

cur=$(( $(brightnessctl get) * 100 / $(brightnessctl max) ))

rows=() active=0 best=999
for i in "${!LEVELS[@]}"; do
	l=${LEVELS[$i]}
	rows+=("$(bash "$BAR" "$l" 100) $(printf '%4s' "$l%")")
	d=$(( l > cur ? l - cur : cur - l ))
	(( d < best )) && best=$d active=$i
done

choice=$(printf '%s\n' "${rows[@]}" | rofi -dmenu -theme "$THEME" \
	-theme-str 'textbox-prompt-colon {str: "[BRI]";}' \
	-p "${cur}%" -a "$active" -selected-row "$active" -format i)

[[ -z "$choice" ]] && exit 0
brightnessctl -q set "${LEVELS[$choice]}%"
pkill -RTMIN+9 waybar
