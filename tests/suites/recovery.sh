# Screens coming and going, a second marrow, leaks, quitting
MUTE=1; . $LIB/env.sh
alive() { kill -0 $M 2>/dev/null && echo alive || echo dead; }
fds() { ls /proc/$M/fd | wc -l; }
for p in wifi bluetooth power notifications shortcuts sound; do $MARROW $p; sleep .3; done; $MARROW close; sleep .6; f0=$(fds)
$MARROW power; sleep .3; hyprctl output create headless T2 >/dev/null; sleep .6; ok "a bar for a new screen" "$(open_ bar)" 2
hyprctl output remove T2 >/dev/null; sleep .5; ok "and none for a gone one" "$(open_ bar) $(alive)" "1 alive"
$MARROW power; sleep .3; hyprctl output create headless T3 >/dev/null; sleep .3; hyprctl dispatch 'hl.dsp.focus({monitor = "T3"})' >/dev/null; $MARROW wifi; sleep .4; hyprctl output remove T3 >/dev/null; sleep .6; ok "the screen goes while its panel is open" "$(open_ bar) $(alive)" "1 alive"
$MARROW close; sleep .4; $MARROW wifi; sleep .5; ok "and it opens on the other" "$(open_ panel)" 1; shot afterscreen
$MARROW close; hyprctl reload >/dev/null; sleep .3; hyprctl eval 'hl.monitor({ output = "WAYLAND-1", disabled = true })' >/dev/null; sleep .4
timeout 2 $MARROW > $OUT/second.txt 2>&1; ok "a second marrow steps aside" "$? $(open_ bar) $(alive)" "1 1 alive"; cat $OUT/second.txt
for i in $(seq 40); do for p in wifi bluetooth notifications shortcuts sound; do $MARROW $p; done; notify-send -t 50 a b; done; $MARROW close; sleep 2; ok "no descriptors leak" "$(fds)" "$f0"; mem
ok "the bar is still whole" "$(open_ bar) $(open_ panel) $(open_ notes)" "1 0 0"; shot end
$MARROW quit; sleep .3; ok "quits" "$(alive) $(open_ bar)" "dead 0"
$MARROW mute >$OUT/gone.txt 2>&1; ok "an action without marrow fails and says so" "$? $(wc -l < $OUT/gone.txt)" "1 1"; cat $OUT/gone.txt
clean
