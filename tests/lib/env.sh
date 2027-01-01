# Sourced by every suite, inside the sandbox. Sets up one screen, private audio, mocked services, then marrow as $M
hyprctl eval 'hl.monitor({ output = "WAYLAND-1", disabled = true })' >/dev/null
export MARROW_RFKILL=$OUT/rfkill; rm -f $OUT/rfkill*
dbus-daemon --session --address=unix:path=/run/user/1000/sysbus --nofork --nopidfile 2>/dev/null & sleep .2
python3 $LIB/services.py unix:path=/run/user/1000/sysbus $OUT/mock.log 2>$OUT/mock.err &
if [ -z "$MUTE" ]; then
# The other two give up at once when PipeWire is not there yet
pipewire >/dev/null 2>&1 & for i in $(seq 50); do [ -S $XDG_RUNTIME_DIR/pipewire-0 ] && break; sleep .1; done; sleep .1
(wireplumber & pipewire-pulse &) >/dev/null 2>&1
for i in $(seq 50); do pactl info >/dev/null 2>&1 && break; sleep .1; done
pactl info >/dev/null 2>&1 || echo "FAIL the sandbox has no sound"
pactl load-module module-null-sink sink_name=spk sink_properties=device.description=Speakers >/dev/null
pactl load-module module-null-sink sink_name=hdmi sink_properties=device.description=HDMI-screen >/dev/null
pactl load-module module-null-sink media.class=Audio/Source/Virtual sink_name=mic channel_map=mono sink_properties=device.description=Microphone >/dev/null; pactl set-default-source mic
# WirePlumber sets a new sink up in its own time and resets its volume then; wait until ours sticks
for i in $(seq 12); do pactl set-default-sink spk; pactl set-sink-volume spk 62%; sleep .25; done
fi
python3 $LIB/pointer.py move 960,600 hold & python3 $LIB/keyboard.py hold & sleep .4
export MARROW_SYSTEM_BUS=/run/user/1000/sysbus
[ -n "$BEFORE" ] && eval "$BEFORE"
$MARROW 2> $OUT/marrow.log & M=$!
sleep 1.6
hyprctl dismissnotify >/dev/null
shot() { grim -o T1 $OUT/$1.png; }
mem() { awk '/^(Rss|Pss|Private_Dirty|SwapPss):/{printf "%s %s  ",$1,$2}' /proc/$M/smaps_rollup; echo; }
vp() { python3 $LIB/pointer.py "$@"; }
# the run ends when the script does; only processes of this sandbox's own pid namespace are visible here
done_() { trap - EXIT; [ "$(cat /proc/1/comm)" = bwrap ] && pkill -x 'pacat|parec|paplay|pipewire|pipewire-pulse|wireplumber|dbus-daemon|python3|marrow'; kill $(jobs -p) 2>/dev/null; }
trap done_ EXIT
vk() { python3 $LIB/keyboard.py "$@"; }
ok() { if [ "$2" = "$3" ]; then echo "PASS $1"; else echo "FAIL $1: got '$2' want '$3'"; fi; }
vol() { pactl get-sink-volume ${1:-spk} | grep -oE '[0-9]+%' | head -1; }
has() { if grep -qE -- "$2" $OUT/mock.log; then echo "PASS $1"; else echo "FAIL $1: no '$2' in the log"; fi; }
clean() { ok 'nothing was complained about' "$(cat $OUT/marrow.log $OUT/mock.err)" ''; }
info() { echo "INFO $*"; }
ws() { hyprctl activeworkspace -j | python3 -c 'import json,sys; print(json.load(sys.stdin)["id"])'; }
open_() { hyprctl layers | grep -c "marrow-$1"; }
