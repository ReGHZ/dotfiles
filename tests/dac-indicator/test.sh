#!/bin/bash
# Tes dac_ascii.sh dengan /proc/asound tiruan. Jalankan: bash tests/dac-indicator/test.sh
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
S="$HERE/../../waybar/.config/waybar/scripts/dac_ascii.sh"
pass=0; fail=0
check() { # nama fixture expected
  local got; got=$(ASOUND_ROOT="$HERE/fixtures/$2" bash "$S" 2>&1)
  if [ "$got" = "$3" ]; then echo "PASS $1"; pass=$((pass+1)); else echo "FAIL $1"; echo "  expected: $3"; echo "  got:      $got"; fail=$((fail+1)); fi
}
check no_usb_card none '{"text": "DAC --", "class": "off", "tooltip": "Tidak ada DAC USB"}'
check idle        idle '{"text": "DAC idle", "class": "idle", "tooltip": "Melody: idle"}'
check rate_44k1   run441 '{"text": "DAC 44.1k", "class": "on", "tooltip": "Melody\nS32_LE @ 44100 Hz"}'
check rate_96k    run96  '{"text": "DAC 96k", "class": "on", "tooltip": "Melody\nS32_LE @ 96000 Hz"}'
echo "== $pass lulus, $fail gagal"; [ $fail -eq 0 ]
