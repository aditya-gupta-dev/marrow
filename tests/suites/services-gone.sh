# Sound, Wi-Fi and Bluetooth services going away and coming back
. $LIB/env.sh
alive() { kill -0 $M 2>/dev/null && echo alive || echo dead; }
kitty --title "$(printf 'Ünïcödé 日本語 🩸 %0200d' 7)" sh -c 'sleep 60' >/dev/null 2>&1 & sleep 1.2; shot title
$MARROW sound; sleep .4; pkill -x pipewire-pulse; sleep .6; $MARROW volume-up; sleep .2; ok "lives without an audio server" "$(alive)" alive; shot noaudio
(pipewire-pulse >/dev/null 2>&1 &); for i in $(seq 30); do pactl info >/dev/null 2>&1 && break; sleep .1; done
pactl load-module module-null-sink sink_name=spk2 sink_properties=device.description=Second >/dev/null; for i in 1 2 3 4 5 6 7 8; do pactl set-default-sink spk2; pactl set-sink-volume spk2 40%; sleep .3; done; sleep 2
$MARROW volume-up; sleep .3; ok "finds it again when it is back" "$(vol spk2)" 42%; shot back
# the services behind Wi-Fi and Bluetooth go away and come back
$MARROW close; pkill -f services.py; sleep .5; $MARROW wifi; sleep .5; shot nowifi; vp move 1805,18; sleep .4; shot nowifi2; ok "lives without the network service" "$(alive) $(open_ panel)" "alive 1"
python3 $LIB/services.py unix:path=/run/user/1000/sysbus $OUT/mock.log 2>$OUT/mock.err & sleep 2.5; shot wifiback; $MARROW bluetooth; sleep .5; shot blueback
ok "still alive" "$(alive)" alive; info "log: $(cat $OUT/marrow.log)"; mem
