# No checks: films every feature, one short scene after another, for the README
. $LIB/demo.sh
mkdir -p "${XDG_CONFIG_HOME}/marrow"; printf '[cat]\nspawn = fixed\nposition = 62\n' > "$XDG_CONFIG_HOME/marrow/marrow.conf"
lua 'hl.config({animations={enabled=true}}); hl.curve("a",{type="bezier",points={{0.3,0},{0.8,0.15}}}); hl.curve("o",{type="bezier",points={{0.16,1},{0.3,1}}}); hl.animation({leaf="windowsIn",enabled=true,speed=4,bezier="o",style="popin 92%"}); hl.animation({leaf="windowsOut",enabled=true,speed=2,bezier="a",style="popin 90%"}); hl.animation({leaf="fadeOut",enabled=true,speed=2,bezier="a"}); hl.animation({leaf="workspaces",enabled=true,speed=4,bezier="o",style="slide"}); hl.animation({leaf="layers",enabled=false})'
rm -rf "$OUT/film"; mkdir "$OUT/film"
# The graphics card does the filming, so that the processor is left to marrow.
scene() { wf-recorder -y -o T1 -D -r 60 -c h264_vaapi -d "$GPU" -p rc_mode=CQP -p qp=16 -f "$OUT/film/$1.mp4" >"$OUT/film/$1.log" 2>&1 & rec=$!; sleep .8; }
cut_() { kill -INT $rec; wait $rec; }
at=960,620; vp move $at
go() { vp glide "$at,$1,${2:-450}"; at=$1; }
press() { go "$1" "${2:-}"; vp click; }
y() { echo $((124 + 38*$1)); }

wall 4; lua 'hl.dispatch(hl.dsp.focus({workspace=2}))'; code sdk/python/music.py; sleep .8
lua 'hl.dispatch(hl.dsp.focus({workspace=1}))'; helps; sleep 1.2
for _ in 1 2 3; do timeout 9 yes >/dev/null & done  # something for the bar to drool over
sleep 2; scene 1-bar; go 73,18 600; vp click; sleep 1.2; press 52,18 300; sleep 1.2; cut_; empty

(pacat --client-name=Firefox /dev/zero & pacat --client-name=mpv /dev/zero & parec -d mic --client-name=Discord >/dev/null &) 2>/dev/null
wall 2
scene 2-sound; press 1720,18 600; sleep .9; go 1735,146; vp down glide 1735,146,1600,146,500 glide 1600,146,1690,146,500 up; at=1690,146; sleep .2
go 1882,307; vp down glide 1882,307,1780,307,500 up; at=1780,307; sleep .8; cut_; $MARROW close; sleep 1
pkill -x pacat; pkill -x parec

wall 3
scene 3-wifi; press 1804,18 600; sleep 1; press 1600,$(y 2); sleep .4; vk text:correcthorse; sleep .3; vk Return; sleep 2.2; cut_; $MARROW close; sleep 1
wall 5
scene 4-bluetooth; press 1832,18 600; sleep 1; press 1600,162; sleep 1.6; cut_; $MARROW close; sleep 1
scene 5-power; press 1880,18 600; sleep 1; go 1800,237; vp down glide 1800,237,1640,237,600 up; at=1640,237; sleep .9; cut_; $MARROW close; sleep 1

wall 4; go 960,620
scene 6-levels; for _ in 1 2 3 4; do $MARROW volume-up; sleep .14; done; sleep .7; for _ in 1 2 3 4 5; do $MARROW light-down; sleep .14; done; sleep .8; cut_; sleep .8
wall 2
scene 7-notifications; notify-send -a Signal Mara "Did you hear that too? It came from under the stairs again & this time it said my name."; sleep 1
notify-send -a Doorbell -u critical "Someone is at the door" "03:12. The camera shows nobody."; sleep 1.9
press 1692,18 500; sleep 1.8; cut_; $MARROW close; sleep 1

wall 1; export OUT; python3 $LIB/media_player.py 2>/dev/null & python3 -B $ROOT/sdk/python/music.py 2>/dev/null & code sdk/python/music.py; sleep 1.6; go 1400,500
scene 8-music; press 1640,18 600; sleep 1.2; press 1612,249; sleep .9; vp click; sleep 1; cut_; $MARROW close; sleep .8; empty

wall 4; helps; sleep 1.2; $MARROW power; sleep 1; go 1300,620
scene 9-closing; $MARROW close; sleep 1.1; hyprctl clients -j | jq -r '.[].pid' | xargs kill; sleep 2.2; cut_
shot end
cat $OUT/marrow.log $OUT/mock.err
