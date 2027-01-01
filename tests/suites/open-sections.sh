# A section that stays open costs nothing: marrow goes back to sleep
. $LIB/env.sh
naps() { awk '/^vol/{print $2}' /proc/$M/status; }
# While something moves marrow wakes for every frame of the screen, which is 60 a second here.
still() { local a b; a=$(naps); sleep 1; b=$(($(naps)-a)); if [ $b -lt 15 ]; then echo "PASS $1 ($b)"; else echo "FAIL $1: woken $b times in a second"; fi; }
still 'asleep with nothing open'
for s in sound wifi bluetooth power notifications shortcuts; do
    $MARROW $s; sleep 1.2; ok "$s is open" "$(open_ panel)" 1; still "asleep with $s open"; $MARROW close; sleep 1
done
# More notifications than fit, and scrolling through them
for i in $(seq 30); do notify-send -a Signal "Message $i" 'It is getting closer.'; done; sleep .5
$MARROW notifications; sleep 1.2; vp move 1700,500 scroll 3; sleep 1; still 'asleep after scrolling'; shot scrolled; $MARROW close
clean
