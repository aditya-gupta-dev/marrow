# No checks: takes a picture of everything, for docs/images and for looking at
. $LIB/env.sh
(pacat --client-name=Firefox /dev/zero & pacat --client-name=mpv /dev/zero & parec --client-name=Discord >/dev/null &) 2>/dev/null; sleep .4
shot bar
for p in sound wifi bluetooth power notifications shortcuts; do $MARROW $p; sleep 1.5; shot $p; done
$MARROW close; sleep .5; shot closed; $MARROW volume-up; sleep .2; shot osd
notify-send -a Signal Mara "Did you hear that too? It came from under the stairs again & this time it said my name."; notify-send -u critical "Battery almost empty" "5% left."; sleep .5; shot notes
mem; grep VmLck /proc/$M/status; cat $OUT/marrow.log $OUT/mock.err
