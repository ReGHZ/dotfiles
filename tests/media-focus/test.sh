#!/bin/bash
# Tes media-focus dengan playerctl tiruan. Jalankan: bash tests/media-focus/test.sh
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
MF="$HERE/../../bin/.local/bin/media-focus"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$T/bin"; ln -s "$HERE/fake-playerctl" "$T/bin/playerctl"
export PATH="$T/bin:$PATH" XDG_RUNTIME_DIR="$T/run" FAKE_STATE="$T/state" FAKE_LOG="$T/log" FAKE_EVENTS="$T/events"
mkdir -p "$XDG_RUNTIME_DIR"
pass=0; fail=0
setup() { printf '%s\n' "$@" > "$FAKE_STATE"; : > "$FAKE_LOG"; }
events() { printf '%s\n' "$@" > "$FAKE_EVENTS"; }
run() { timeout 5 bash "$MF" --once; }
ok()   { echo "PASS $1"; pass=$((pass+1)); }
bad()  { echo "FAIL $1: $2"; fail=$((fail+1)); }
has()  { grep -qx -- "$1" "$FAKE_LOG"; }
ran()  { grep -q -- "--all-players --follow" "$FAKE_LOG"; }

t=pauses_other_playing
setup "adam Playing" "firefox.instance_1 Playing"; events "adam Playing"; run
if has "-p firefox.instance_1 pause" && ! has "-p adam pause"; then ok $t; else bad $t "log: $(tr '\n' ';' < "$FAKE_LOG")"; fi

t=stopped_event_resumes_nothing
setup "adam Stopped" "firefox.instance_1 Paused"; events "adam Stopped"; run
if ran && ! grep -qE ' (play|pause)$' "$FAKE_LOG"; then ok $t; else bad $t "log: $(tr '\n' ';' < "$FAKE_LOG")"; fi

t=ignores_playerctld
setup "adam Playing" "playerctld Playing"; events "adam Playing"; run
if ran && ! has "-p playerctld pause"; then ok $t; else bad $t "log: $(tr '\n' ';' < "$FAKE_LOG")"; fi

t=ignores_events_from_playerctld
setup "adam Playing" "playerctld Playing"; events "playerctld Playing"; run
if ran && ! grep -q ' pause$' "$FAKE_LOG"; then ok $t; else bad $t "log: $(tr '\n' ';' < "$FAKE_LOG")"; fi

t=only_player_no_calls
setup "adam Playing"; events "adam Playing"; run
if ran && ! grep -q ' pause$' "$FAKE_LOG"; then ok $t; else bad $t "log: $(tr '\n' ';' < "$FAKE_LOG")"; fi

t=single_instance
setup "adam Playing" "firefox.instance_1 Playing"; events "adam Playing"
flock "$XDG_RUNTIME_DIR/media-focus.lock" sleep 3 & L=$!; sleep 0.3
start=$(date +%s%N); timeout 5 bash "$MF" --once; rc=$?; ms=$(( ($(date +%s%N)-start)/1000000 ))
kill $L 2>/dev/null; wait $L 2>/dev/null
if [ $rc -eq 0 ] && [ $ms -lt 1000 ] && [ ! -s "$FAKE_LOG" ]; then ok $t; else bad $t "rc=$rc ms=$ms log=$(tr '\n' ';' < "$FAKE_LOG")"; fi

echo "== $pass lulus, $fail gagal"; [ $fail -eq 0 ]
