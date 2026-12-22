#!/bin/bash
# Tes skrip eww media & spectrum dengan playerctl/cava tiruan. Jalankan: bash tests/eww-media/test.sh
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
SCRIPTS="$HERE/../../eww/.config/eww/scripts"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$T/bin"; ln -s "$HERE/fake-playerctl" "$T/bin/playerctl"; ln -s "$HERE/fake-cava" "$T/bin/cava"
export PATH="$T/bin:$PATH" XDG_RUNTIME_DIR="$T" FAKE_LOG="$T/log" FAKE_EVENTS="$T/events"
pass=0; fail=0
ok()  { echo "PASS $1"; pass=$((pass+1)); }
bad() { echo "FAIL $1: $2"; fail=$((fail+1)); }
events() { printf '%s\n' "$@" > "$FAKE_EVENTS"; : > "$FAKE_LOG"; }
media_last() { timeout 10 python3 "$SCRIPTS/media" 2>/dev/null | tail -n1; }
field() { python3 -c "import json,sys; print(json.loads(sys.argv[1]).get(sys.argv[2]))" "$1" "$2"; }

ADAM_P="Playing|Aimer|Re: I Am|240000000|adam"
ADAM_S="Paused|Aimer|Re: I Am|240000000|adam"
YT_P="Playing|Shin Derra|Stranger Than Heaven|200000000|firefox"
YT_S="Paused|Shin Derra|Stranger Than Heaven|200000000|firefox"

t=media_playing_wins_over_paused
events "$YT_S" "$ADAM_P" "$YT_S"; j=$(media_last)
if [ "$(field "$j" title)" = "Re: I Am" ] && [ "$(field "$j" playing)" = "True" ] && [ "$(field "$j" player)" = "adam" ]; then ok $t; else bad $t "$j"; fi

t=media_keeps_last_player_when_all_paused
events "$ADAM_P" "$YT_S" "$ADAM_S"; j=$(media_last)
if [ "$(field "$j" title)" = "Re: I Am" ] && [ "$(field "$j" playing)" = "False" ] && [ "$(field "$j" show)" = "True" ]; then ok $t; else bad $t "$j"; fi

t=media_switches_to_new_playing
events "$ADAM_P" "$YT_P" "$ADAM_S"; j=$(media_last)
if [ "$(field "$j" title)" = "Stranger Than Heaven" ] && [ "$(field "$j" player)" = "firefox" ]; then ok $t; else bad $t "$j"; fi

t=spectrum_keeps_cava_when_other_pauses
events "adam Playing" "firefox Paused"; timeout 10 python3 "$SCRIPTS/spectrum" > /dev/null 2>&1
seq=$(tr '\n' ',' < "$FAKE_LOG")
if [ "$seq" = "event adam Playing,start,event firefox Paused,eof,stop," ]; then ok $t; else bad $t "$seq"; fi

t=spectrum_stops_when_none_playing
events "adam Playing" "adam Paused"; timeout 10 python3 "$SCRIPTS/spectrum" > /dev/null 2>&1
seq=$(tr '\n' ',' < "$FAKE_LOG")
if [ "$seq" = "event adam Playing,start,event adam Paused,stop,eof," ]; then ok $t; else bad $t "$seq"; fi

t=media_drops_player_that_quit
events "$ADAM_P" "$YT_S" "||||adam"; j=$(FAKE_PLAYERS=firefox media_last)
if [ "$(field "$j" title)" = "Stranger Than Heaven" ] && [ "$(field "$j" player)" = "firefox" ]; then ok $t; else bad $t "$j"; fi

t=spectrum_stops_when_playing_player_quits
events "adam Playing" "adam "; FAKE_PLAYERS=firefox timeout 10 python3 "$SCRIPTS/spectrum" > /dev/null 2>&1
seq=$(tr '\n' ',' < "$FAKE_LOG")
if [ "$seq" = "event adam Playing,start,event adam ,stop,eof," ]; then ok $t; else bad $t "$seq"; fi

t=media_seeds_players_already_playing_at_start
printf '%s\n' "$ADAM_P" "$YT_S" > "$T/seed"; events "$YT_S"; j=$(FAKE_SEED="$T/seed" media_last)
if [ "$(field "$j" title)" = "Re: I Am" ] && [ "$(field "$j" playing)" = "True" ]; then ok $t; else bad $t "$j"; fi

t=spectrum_seeds_players_already_playing_at_start
events "firefox Paused"; FAKE_SEED="$T/seed" timeout 10 python3 "$SCRIPTS/spectrum" > /dev/null 2>&1
seq=$(tr '\n' ',' < "$FAKE_LOG")
if [ "$seq" = "start,event firefox Paused,eof,stop," ]; then ok $t; else bad $t "$seq"; fi

echo "== $pass lulus, $fail gagal"; [ $fail -eq 0 ]
