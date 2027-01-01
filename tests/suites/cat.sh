# The cat's settings, and what she makes of a real window
MUTE=1; export CONF=$HOME/.config/marrow/marrow.conf; 
BEFORE='hyprctl eval "hl.config({animations={enabled=true}}); hl.curve(\"a\",{type=\"bezier\",points={{0.3,0},{0.8,0.15}}}); hl.animation({leaf=\"windowsOut\",enabled=true,speed=2,bezier=\"a\",style=\"popin 90%\"}); hl.animation({leaf=\"fadeOut\",enabled=true,speed=2,bezier=\"a\"}); hl.window_rule({match={class=\"float\"}, float=true, size={\"800\",\"500\"}, move={\"300\",\"400\"}})" >/dev/null'
. $LIB/env.sh; export PYTHONPATH=$LIB
say() { mkdir -p "${CONF%/*}"; { echo '[cat]'; printf '%s\n' "$@"; } > "$CONF"; }
ends() { hyprctl animations -j | jq -r '[.[0][] | select(.name=="windowsOut" or .name=="fadeOut")] | sort_by(.name) | map("\(.bezier) \(.speed|round)") | join(", ")'; }
ok 'windows are held still for her' "$(ends)" 'marrow-hold 1, marrow-hold 1'
# A window in one flat colour, so that it can be found again in the picture
red() { kitty -o confirm_os_window_close=0 -o remember_window_size=no -o background=#c02040 -o background_opacity=1 --class float sh -c 'printf "\033[?25l"; sleep 90' >/dev/null 2>&1 & sleep 1; }
reds() { magick "$OUT/$1.png" -crop "$2" +repage -fuzz 12% -fill white -opaque '#c02040' -fill black +opaque white -format '%[fx:int(mean*100)]' info:; }
life() { python3 - <<'P'
from watch import *
import time
for c in json.loads(ask('j/clients')): os.kill(c['pid'],15)
s,m,a,b=watch(3.4); print(round(b-a,2) if s else 0)
P
}
between() { if [ "$(echo "$2 > $3 && $2 < $4" | bc)" = 1 ]; then echo "PASS $1 ($2)"; else echo "FAIL $1: $2 is not between $3 and $4"; fi; }
say 'spawn = fixed' 'position = 0' 'speed = 0.5'; red
(sleep .75; shot bent) & (sleep 1.3; shot sliding) & life > $OUT/slow
between 'half the speed, twice the time' "$(cat $OUT/slow)" 2.4 3.1
between 'it is the window itself that bends: its top is still there' "$(reds bent 700x40+350+410)" 85 101
between 'and its foot has gone to the left corner' "$(reds sliding 300x200+800+680)" -1 2
# A large window is drawn in a coarser way, and its surface is larger than hers
say 'spawn = fixed' 'position = 30' 'speed = 0.5'; kitty -o confirm_os_window_close=0 -o background=#c02040 -o background_opacity=1 --class large sh -c 'printf "\033[?25l"; sleep 90' >/dev/null 2>&1 & sleep 1
(sleep .3; shot laid) & (sleep .75; shot large) & life > $OUT/large
between 'a large window lies there as it was at first' "$(reds laid 1880x700+20+60)" 97 101
between 'and bends over all of its width' "$(reds large 1700x40+110+60)" 85 101
say 'speed = 1'; kitty -o confirm_os_window_close=0 --class large sh -c 'seq 999; sleep 90' >/dev/null 2>&1 & sleep 1
hyprctl eval 'hl.monitor({ output = "T1", mode = "1920x1080@144", position = "0x0", scale = 1 })' >/dev/null; sleep .5
busy() { awk '{print int($1/1000000)}' /proc/$M/schedstat; }; naps() { awk '/^vol/{print $2}' /proc/$M/status; }
a=$(busy); n=$(naps); pkill -x kitty; sleep 1.6
between 'at 144 Hz she is awake for every frame' "$(($(naps)-n))" 300 700
between 'and works less than half of the time, in ms' "$(($(busy)-a))" 20 640
say 'speed = 2'; red; between 'twice the speed, half the time' "$(life)" .5 .85
say 'enabled = off'; red; between 'switched off in the file, she does not come' "$(life)" -1 .01
ok 'and windows close as they did' "$(ends)" 'a 2, a 2'
$MARROW cat; ok 'the command turns her on again in the file' "$(cat "$CONF")" "$(printf '[cat]\nenabled = on')"; ok 'and holds windows still again' "$(ends)" 'marrow-hold 1, marrow-hold 1'
$MARROW cat-spawn; ok 'another keeps her in one place' "$(grep spawn "$CONF")" 'spawn = fixed'
$MARROW cat-spawn; ok 'or lets her go anywhere' "$(grep spawn "$CONF")" 'spawn = random'
ok 'nothing was complained about' "$(cat $OUT/marrow.log)" ''
cp "$ROOT/extras/marrow.conf" "$CONF"; $MARROW cat; $MARROW cat; sleep .2; ok 'the example settings are understood, and only the value changes' "$(cat $OUT/marrow.log; diff <(tr -s ' ' < "$CONF") <(tr -s ' ' < "$ROOT/extras/marrow.conf"))" ''
say 'speed = fast' 'tail = long'; red; between 'mistakes in the file do not stop her' "$(life)" 1.2 1.6
ok 'but are told once' "$(cat $OUT/marrow.log)" "marrow: $CONF, line 2: speed has to be a number from 0.1 to 10, not \"fast\"; line 3: there is no setting \"tail\""
$MARROW quit; sleep .4; ok 'when marrow ends, windows close as they did' "$(ends)" 'a 2, a 2'
