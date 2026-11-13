#!/usr/bin/env bash
# Battery popup (click on waybar BAT:/CHG:). Header = level + state + time;
# power profiles are listed directly (current one marked), plus diagnostics.

THEME="$HOME/.config/rofi/themes/popup.rasi"
BAR="$HOME/.config/waybar/scripts/braille_bar.sh"
PROFILES=(power-saver balanced performance)

shopt -s nullglob
bats=(/sys/class/power_supply/BAT*)
b=${bats[0]}
cap=$(cat "$b/capacity" 2>/dev/null || echo 0)
status=$(cat "$b/status" 2>/dev/null || echo Unknown)

# time to empty / to full from the kernel counters (charge_* or energy_*)
left=""
if [[ -r "$b/charge_now" ]]; then now=$(<"$b/charge_now") full=$(<"$b/charge_full") rate=$(<"$b/current_now")
elif [[ -r "$b/energy_now" ]]; then now=$(<"$b/energy_now") full=$(<"$b/energy_full") rate=$(<"$b/power_now")
fi
if [[ -n "$rate" ]] && (( rate > 0 )); then
	case "$status" in
		Discharging) mins=$(( now * 60 / rate )); left="$((mins / 60))h$(printf "%02d" $((mins % 60)))m" ;;
		Charging)    mins=$(( (full - now) * 60 / rate )); left="$((mins / 60))h$(printf "%02d" $((mins % 60)))m" ;;
	esac
fi
[[ "$status" == "Full" || "$status" == "Not charging" ]] && left="full"

cur_profile=$(powerprofilesctl get 2>/dev/null)
rows=() active=""
for i in "${!PROFILES[@]}"; do
	rows+=("[PROFILE] ${PROFILES[$i]}")
	[[ "${PROFILES[$i]}" == "$cur_profile" ]] && active=$i
done
rows+=("[DIAG]    powertop" "[HEALTH]  battery health")

args=()
[[ -n "$active" ]] && args=(-a "$active" -selected-row "$active")
mesg="$(bash "$BAR" "$cap" 100)  ${status,,}${left:+ · $left}"

choice=$(printf '%s\n' "${rows[@]}" | rofi -dmenu -theme "$THEME" \
	-theme-str 'textbox-prompt-colon {str: "[BAT]";}' \
	-p "${cap}%" -mesg "$mesg" "${args[@]}" -format i)

[[ -z "$choice" ]] && exit 0
if (( choice < ${#PROFILES[@]} )); then
	powerprofilesctl set "${PROFILES[$choice]}" &&
		notify-send -a "Power Manager" "[PROFILE] ${PROFILES[$choice]}"
elif (( choice == ${#PROFILES[@]} )); then
	kitty -e sudo powertop
else
	notify-send -a "Battery" "[HEALTH]" "$(upower -i "$(upower -e | grep battery | head -1)" | grep -E 'model|capacity|cycle|energy-full')"
fi
