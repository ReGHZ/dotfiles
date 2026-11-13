#!/bin/bash

until hyprctl activewindow -j &>/dev/null; do
	sleep 0.5
done

EWW_PANEL_HIDDEN="${XDG_RUNTIME_DIR:-/tmp}/eww-panel-hidden"

# Ensure waybar is not already running from previous session
pkill -x waybar 2>/dev/null
sleep 0.5

while true; do
	clients=$(hyprctl activewindow -j | jq -r '.class // empty')

    	if [[ -n "$clients" ]]; then
        	# Window(s) open — use horizontal bar
		if eww active-windows 2>/dev/null | grep -q sysinfo; then
			eww close sysinfo 2>/dev/null
			sleep 0.3
		fi
        	# This script is the ONLY place that starts waybar; other scripts just kill it.
        	if ! pgrep -x waybar > /dev/null 2>&1; then
            		waybar -c ~/.config/waybar/config.jsonc -s ~/.config/waybar/style.css > /dev/null 2>&1 &
            		sleep 0.2
        	fi
    	else
        	# No windows open — eww
		pkill -x waybar 2>/dev/null
		pkill -f "mediaplayer.py" 2>/dev/null
		sleep 0.3
		
		# Super+W (eww-panel-toggle) creates this flag to hide the panel
		if [[ -e "$EWW_PANEL_HIDDEN" ]]; then
			eww active-windows 2>/dev/null | grep -q sysinfo && eww close sysinfo 2>/dev/null
        	elif ! eww active-windows 2>/dev/null | grep -q sysinfo; then
        		eww open sysinfo 2>/dev/null
		fi
    	fi

    	sleep 1
done
