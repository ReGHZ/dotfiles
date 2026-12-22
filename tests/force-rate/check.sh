#!/bin/bash
# Cek aturan force-rate: putar hening 2 detik dengan pacat (tanpa role, role=event, role=Music)
# lalu baca node.force-rate stream-nya dari pw-dump. "-" = properti tidak ada.
# Juga klien PipeWire native (pw-play) dan ALSA (aplay -D pipewire).
# Stream perekam TIDAK boleh kena: rec_native (cava, klien native) dan rec_pulse (peak meter pavucontrol).
# Aturan Pulse berlaku per aplikasi (tidak tahu arah stream), jadi pavucontrol dikecualikan lewat nama binary.
# Lulus kalau hasilnya persis: none:0 event:- music:0 native:0 alsa:0 rec_pulse:- rec_native:-
set -u
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
head -c 352800 /dev/zero > "$T/z.raw"   # 2 detik s16le stereo 44.1k
cp "$(command -v parec)" "$T/pavucontrol"
python3 -I -c "
import wave,sys
w=wave.open(sys.argv[1],'wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(44100); w.writeframes(bytes(352800)); w.close()" "$T/z.wav"
probe() { # $1 = label, sisanya argumen tambahan pacat
  local label=$1; shift
  case "$label" in
    native) pw-play -P "{ media.name = fr-check-$label }" "$T/z.wav" & ;;
    rec_pulse)  "$T/pavucontrol" -r -d "$SINK.monitor" --rate=25 --format=float32le --channels=1 --property=media.name=fr-check-$label > /dev/null & ;;  # parec bernama pavucontrol: peak meter
    rec_native) pw-record --target "$SINK" -P "{ stream.capture.sink = true media.name = fr-check-$label }" "$T/r.wav" & ;;
    alsa)   PIPEWIRE_PROPS="{ media.name = fr-check-$label }" aplay -q -D pipewire "$T/z.wav" & ;;
    *)      pacat -p --format=s16le --rate=44100 --channels=2 --raw --property=media.name=fr-check-$label "$@" "$T/z.raw" & ;;
  esac
  local pid=$!; sleep 0.8
  local v
  v=$(pw-dump 2>/dev/null | python3 -I -c "
import json,sys
for o in json.load(sys.stdin):
    p=((o.get('info') or {}).get('props') or {})
    if p.get('media.name')=='fr-check-$label' and p.get('media.class') in ('Stream/Output/Audio','Stream/Input/Audio'):
        v=p.get('node.force-rate'); print('-' if v is None else v); break
else: print('?')")
  kill $pid 2>/dev/null; wait $pid 2>/dev/null
  printf '%s:%s' "$label" "$v"
}
MOD=$(pactl load-module module-null-sink sink_name=frcheck sink_properties=device.description=frcheck); SINK=frcheck; sleep 1
line="$(probe none) $(probe event --property=media.role=event) $(probe music --property=media.role=Music) $(probe native) $(probe alsa) $(probe rec_pulse) $(probe rec_native)"
pactl unload-module "$MOD"
echo "$line"
[ "$line" = "none:0 event:- music:0 native:0 alsa:0 rec_pulse:- rec_native:-" ]
