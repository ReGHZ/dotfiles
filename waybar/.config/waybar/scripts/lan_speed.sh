#!/usr/bin/env bash
# waybar custom/lan: link speed of the wired interface (e.g. "NET: eth 1G").
# Empty output = no cable/link -> module hidden, the normal network module
# (wifi) shows instead. class "slow" when below gigabit.

for dev in /sys/class/net/en*; do
	[ -e "$dev" ] || continue
	[ "$(cat "$dev/operstate" 2>/dev/null)" = up ] || continue
	ifname=${dev##*/}
	speed=$(cat "$dev/speed" 2>/dev/null)
	duplex=$(cat "$dev/duplex" 2>/dev/null)

	case $speed in
	''|-1) label="?" ;;
	*) if [ "$speed" -ge 1000 ] && [ $((speed % 1000)) -eq 0 ]; then
		label="$((speed / 1000))G"
	   else
		label="${speed}M"
	   fi ;;
	esac

	class=ok
	[ -n "$speed" ] && [ "$speed" != -1 ] && [ "$speed" -lt 1000 ] && class=slow

	ip=$(ip -4 -o addr show dev "$ifname" 2>/dev/null | awk '{print $4; exit}')
	printf '{"text":"NET: eth %s","class":"%s","tooltip":"[%s]\\nSPEED: %s Mbps %s\\nIP: %s"}\n' \
		"$label" "$class" "$ifname" "${speed:-?}" "${duplex:-?}" "${ip:--}"
	exit 0
done
echo ""
