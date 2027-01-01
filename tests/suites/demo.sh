# No checks: takes the screenshots for the README, with the pictures in wallpapers/ behind them
. $LIB/demo.sh
(pacat --client-name=Firefox /dev/zero & pacat --client-name=mpv /dev/zero & parec --client-name=Discord >/dev/null &) 2>/dev/null
wall 4 && { helps; sleep 1.2; shot desktop; empty; }
wall 2 && { open sound; shot sound; $MARROW close; }
wall 3 && { open wifi; shot wifi; $MARROW close; }
wall 5 && { open bluetooth; shot bluetooth; $MARROW close; }
wall 7 && { open power; shot power; $MARROW close; }
wall 9 && { sleep .5; $MARROW volume-up; sleep .25; shot level; sleep 1.5; }
wall 6 && {
    notify-send -a Signal Mara "Did you hear that too? It came from under the stairs again & this time it said my name."
    notify-send -a Doorbell -u critical "Someone is at the door" "03:12. The camera shows nobody."; sleep .7; shot notifications
}
wall 8 && { open notifications; shot list; $MARROW close; }
cat $OUT/marrow.log $OUT/mock.err
