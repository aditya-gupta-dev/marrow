# Sourced with CMD set to one of the three music players
MUTE=1; . $LIB/env.sh; export OUT
ok "there is a player to talk to" "$(which playerctl)" /usr/bin/playerctl
$CMD 2>$OUT/music.err & P=$!; sleep 1; shot none; ok "nothing playing, nothing in the bar" "$(kill -0 $P && echo alive)" alive
python3 $LIB/media_player.py 2>$OUT/mpris.err & sleep 1.2; shot playing
$MARROW music; sleep .6; shot open; pl() { sleep .5; ok "$1" "$(tail -1 $OUT/player.log)" "$2"; }
vp move 1612,249 click; pl "pause" PlayPause; shot paused; vp click; pl "and play" PlayPause
vp move 1670,249 click; pl next Next; shot next; vp move 1554,249 click; pl previous Previous
vp move 1708,182 down; sleep .05; vp up; sleep .5; s=$(grep -oE '[0-9]+$' $OUT/player.log | tail -1); ok "a click on the line seeks" "$([ ${s:-0} -gt 120 ] && [ $s -lt 134 ] && echo yes)" yes; info "sought to $s of 254"; shot sought
$MARROW music next; pl "a key could press next" Next; $MARROW close; sleep .4; vp move 1700,18 rclick; pl "right-click pauses" PlayPause
info "memory: $(for p in $P $(pgrep -P $P) $(pgrep -f 'playerctl metadata'); do awk '/^Name|^VmRSS|RssAnon/{printf "%s %s ",$1,$2}' /proc/$p/status; echo -n "pss $(awk '/^Pss:/{print $2}' /proc/$p/smaps_rollup) | "; done)"
a=$(awk '{print $1}' /proc/$P/schedstat); sleep 5; info "cpu while closed, 5 s: $(( ($(awk '{print $1}' /proc/$P/schedstat)-a)/1000 )) us"
pkill -f media_player.py; sleep .8; $MARROW music; sleep .5; shot stopped; clean; ok "nor by it" "$(cat $OUT/music.err)" ""
