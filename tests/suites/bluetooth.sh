# Pairing, codes, connecting, forgetting, a blocked radio
MUTE=1
. $LIB/env.sh
vp move 1833,18 click; sleep 1.3; ok "the Bluetooth icon opens the panel" "$(open_ panel)" 1; has "it looks around" StartDiscovery; has "with an agent" 'RegisterAgent /marrow/agent KeyboardDisplay'; shot list
# Headphones 124, MX Keys 162, head, Pixel 232, Old mouse 270
vp move 1600,232 click; sleep .3; shot pixel; vp move 1555,274 click; sleep .6; has "pairing starts" '^Pair Pixel$'; has "looking stops meanwhile" StopDiscovery; shot match
vp move 1580,354 click; sleep 1.2; has "the number is confirmed" '^Paired Pixel'; has "it is trusted" 'Set Trusted'; has "and connected" '^Connect Pixel$'; shot paired
$MARROW close; sleep .5; ok "the agent goes with the panel" "$(grep -c UnregisterAgent $OUT/mock.log)" 1
$MARROW bluetooth; sleep 1.3; shot list2
# Headphones, MX Keys, Pixel paired; head; Old mouse 270
vp move 1600,270 click; sleep .3; vp move 1555,312 click; sleep .6; shot pin; vk text:4711 Return; sleep 1.2; has "a code is typed" '^Paired Old mouse 4711$'; shot pinned
$MARROW close; sleep .5; $MARROW bluetooth; sleep 1; vp move 1600,162 click; sleep .3; vp move 1560,204 click; sleep .9; has "connecting to what is away" '^Connect MX Keys$'; shot away
vp move 1600,162 click; sleep .3; vp move 1600,124 click; sleep .3; vp move 1580,166 click; sleep .6; has "disconnect" '^Unlink Headphones$'; shot unlinked
vp move 1655,166 click; sleep .9; has "forget" '^RemoveDevice /org/bluez/hci0/dev_1$'; shot forgotten
vp move 1874,79 click; sleep .8; has "off" '^Set Powered 0$'; shot off; touch $OUT/rfkill.blocked; : > $OUT/rfkill
vp move 1874,79 click; sleep .5; ok "a blocked radio is unblocked" "$(od -An -tx1 $OUT/rfkill | tr -d ' \n')" 0000000002030000; sleep 1.2; ok "and asked twice" "$(grep -c '^Set Powered 1$' $OUT/mock.log)" 2; shot on
clean
