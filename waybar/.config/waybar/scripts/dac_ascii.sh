#!/bin/bash
# Info DAC USB untuk waybar (custom/dac): sample rate yang sedang berjalan di DAC. Tanpa tombol.
#   DAC 96k    -> DAC USB sedang memutar di 96 kHz
#   DAC idle   -> DAC USB terpasang, tidak ada yang memutar
#   DAC --     -> tidak ada DAC USB (speaker/jack bawaan saja)
# Bit tidak ditampilkan: lewat PipeWire DAC selalu dibuka dengan wadah 32-bit (S32_LE),
# jadi angkanya tidak mencerminkan isi lagu. Format lengkap ada di tooltip.

ROOT=${ASOUND_ROOT:-/proc/asound}

out() { printf '{"text": "%s", "class": "%s", "tooltip": "%s"}\n' "$1" "$2" "$3"; }

card=""
for c in "$ROOT"/card[0-9]*; do
  if [ -e "$c/usbid" ] && [ -d "$c/pcm0p" ]; then card=$c; break; fi
done

if [ -z "$card" ]; then
  out "DAC --" "off" "Tidak ada DAC USB"
  exit 0
fi

name=$(cat "$card/id" 2>/dev/null)
status=$(head -n1 "$card/pcm0p/sub0/status" 2>/dev/null)

if [ -z "$status" ] || [ "$status" = "closed" ]; then
  out "DAC idle" "idle" "$name: idle"
  exit 0
fi

fmt=$(awk '/^format:/{print $2}' "$card/pcm0p/sub0/hw_params")
rate=$(awk '/^rate:/{print $2}' "$card/pcm0p/sub0/hw_params")
khz=$(awk -v r="$rate" 'BEGIN { k = r / 1000; if (k == int(k)) printf "%dk", k; else printf "%.1fk", k }')

out "DAC $khz" "on" "$name\\n$fmt @ $rate Hz"
