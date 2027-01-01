# Saved networks, leaving one, the switch
MUTE=1; . $LIB/env.sh
y() { echo $((124 + 38*$1)); }
$MARROW wifi; sleep 1.2; shot again
vp move 1600,$(y 1) click; sleep .4; vk Return; sleep 1.2; has "a saved network joins with its own password" '^Activate Attic$'; shot stale
vk text:atticnew1 Return; sleep 1.6; has "a changed password makes a new profile" '^Add Attic wpa-psk atticnew1$'; has "and the old one goes" '^Delete Attic$'; ok "only once" "$(grep -c '^Delete Attic' $OUT/mock.log)" 1; shot fresh
$MARROW close; sleep .5; $MARROW wifi; sleep .8; vp move 1600,$(y 0) click; sleep .5; shot here
vp move 1580,160 click; sleep .5; has "disconnect" '^Disconnect$'; shot left
vp move 1655,160; sleep .2; vp move 1600,$(y 4) click; sleep .4; shot open
$MARROW close; sleep .5; $MARROW wifi; sleep .8; shot before
vp move 1874,79 click; sleep .4; has "the switch" '^Set WirelessEnabled 0$'; shot off; vp move 1874,79 click; sleep .4; has "and on again" '^Set WirelessEnabled 1$'
vk Escape; sleep .5; ok "escape closes" "$(open_ panel)" 0
clean
