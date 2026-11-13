#!/usr/bin/env bash
# Volume popup (click on waybar VOL:). Levels + speaker/mic mute toggles.
# Rows show the current STATE ("on"/"muted"); selecting a toggle flips it.
# Muted rows are drawn as urgent. Scroll on the module = 1% steps.

THEME="$HOME/.config/rofi/themes/popup.rasi"
BAR="$HOME/.config/waybar/scripts/braille_bar.sh"
LEVELS=(10 30 50 70 100)

spk=$(wpctl get-volume @DEFAULT_AUDIO_SINK@)
vol=$(awk '{print int($2 * 100 + 0.5)}' <<< "$spk")
[[ "$spk" == *MUTED* ]] && spk_muted=1 || spk_muted=0
mic=$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@ 2>/dev/null)
[[ "$mic" == *MUTED* ]] && mic_muted=1 || mic_muted=0

rows=() active="" best=999
for i in "${!LEVELS[@]}"; do
	l=${LEVELS[$i]}
	rows+=("$(bash "$BAR" "$l" 100) $(printf '%4s' "$l%")")
	d=$(( l > vol ? l - vol : vol - l ))
	(( d < best )) && best=$d active=$i
done
n=${#LEVELS[@]}
urgent=()
(( spk_muted )) && { rows+=("[SPK]   muted"); urgent+=("$n"); } || rows+=("[SPK]   on")
(( mic_muted )) && { rows+=("[MIC]   muted"); urgent+=("$((n + 1))"); } || rows+=("[MIC]   on")
rows+=("[MIXER] pavucontrol")

args=(-a "$active" -selected-row "$active")
(( ${#urgent[@]} )) && args+=(-u "$(IFS=,; echo "${urgent[*]}")")
(( spk_muted )) && prompt="muted" || prompt="${vol}%"

choice=$(printf '%s\n' "${rows[@]}" | rofi -dmenu -theme "$THEME" \
	-theme-str 'textbox-prompt-colon {str: "[VOL]";}' \
	-p "$prompt" "${args[@]}" -format i)

[[ -z "$choice" ]] && exit 0
if (( choice < n )); then
	wpctl set-volume @DEFAULT_AUDIO_SINK@ "${LEVELS[$choice]}%"
	wpctl set-mute @DEFAULT_AUDIO_SINK@ 0
elif (( choice == n )); then
	wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
elif (( choice == n + 1 )); then
	wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle
else
	pavucontrol &
fi
pkill -RTMIN+10 waybar
