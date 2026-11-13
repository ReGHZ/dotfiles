#!/usr/bin/env bash

# Import Current Theme
type="$HOME/.config/rofi/themes"
style='popup.rasi'
# waybar visible (windows open) -> dropdown under the PWR module (top-left);
# no waybar (empty workspace, only eww) -> screen center
if pgrep -x waybar >/dev/null 2>&1; then
	place='window {location: northwest; anchor: northwest; x-offset: 9px; y-offset: 9px;}'
else
	place='window {location: center; anchor: center; x-offset: 0px; y-offset: 0px;}'
fi
theme="$type/$style"

# Theme Elements
prompt="$(hostname)"
mesg="uptime $(uptime -p | sed -e 's/up //g')"

if [[ "$theme" == *'themes'* ]]; then
	list_col='1'
	list_row='6'
fi

# Options (pure ASCII)
option_1="[LOCK]"
option_2="[LOGOUT]"
option_3="[SUSPEND]"
option_4="[HIBERNATE]"
option_5="[REBOOT]"
option_6="[SHUTDOWN]"
yes='[YES]'
no='[NO]'

# Rofi CMD
rofi_cmd() {
	rofi -theme-str "$place" \
		-theme-str "listview {columns: $list_col; lines: $list_row;}" \
		-theme-str 'textbox-prompt-colon {str: "[PWR]";}' \
		-dmenu \
		-p "$prompt" \
		-mesg "$mesg" \
		-markup-rows \
		-theme "$theme"
}

# Confirmation CMD
confirm_cmd() {
	rofi -theme-str "$place" \
		-theme-str 'mainbox {orientation: vertical; children: [ "message", "listview" ];}' \
		-theme-str 'listview {columns: 2; lines: 1;}' \
		-theme-str 'element-text {horizontal-align: 0.5;}' \
		-theme-str 'textbox {horizontal-align: 0.5;}' \
		-dmenu \
		-p 'Confirmation' \
		-mesg 'are you sure?' \
		-theme "$theme"
}

# Confirmation logic
confirm_exit() {
	echo -e "$yes\n$no" | confirm_cmd
}

confirm_run () {	
	selected="$(confirm_exit)"
	if [[ "$selected" == "$yes" ]]; then
        ${1} && ${2} && ${3}
    else
        exit
    fi	
}

# Run selected command
run_cmd() {
	case "$1" in
		'--opt1') pidof hyprlock || hyprlock ;;
		'--opt2') confirm_run "$HOME/.local/bin/hypr-exit logout" ;;
		'--opt3') confirm_run 'amixer set Master mute' 'systemctl suspend' ;;
		'--opt4') confirm_run 'systemctl hibernate' ;;
		'--opt5') confirm_run "$HOME/.local/bin/hypr-exit reboot" ;;
		'--opt6') confirm_run "$HOME/.local/bin/hypr-exit poweroff" ;;
	esac
}

# Run rofi menu
chosen="$(echo -e "$option_1\n$option_2\n$option_3\n$option_4\n$option_5\n$option_6" | rofi_cmd)"

case "$chosen" in
	"$option_1") run_cmd --opt1 ;;
	"$option_2") run_cmd --opt2 ;;
	"$option_3") run_cmd --opt3 ;;
	"$option_4") run_cmd --opt4 ;;
	"$option_5") run_cmd --opt5 ;;
	"$option_6") run_cmd --opt6 ;;
esac
