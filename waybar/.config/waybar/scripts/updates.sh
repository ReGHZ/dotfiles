#!/usr/bin/env bash
# waybar custom/pacman: number of pending updates (empty = hide module).
# checkupdates exit codes: 0 = updates listed, 2 = none, 1 = error (offline,
# slow/broken mirror, another checkupdates holding its lock). Waybar only runs
# this once per hour, so an error right after boot used to leave the module
# empty for an hour; retry a few times instead.

for delay in 0 20 60 180; do
	sleep "$delay"
	list=$(checkupdates 2>/dev/null)
	case $? in
	0) wc -l <<<"$list"; exit 0 ;;
	2) echo ""; exit 0 ;;
	esac
done
echo ""
