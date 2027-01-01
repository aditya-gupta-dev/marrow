# Joining a Wi-Fi network with a password
MUTE=1; . $LIB/env.sh
y() { echo $((124 + 38*$1)); }
vp move 1805,18 click; sleep 1.4; ok "the Wi-Fi icon opens the panel" "$(open_ panel)" 1; has "it scans" RequestScan; shot list
vp move 1600,$(y 2) click; sleep .4; vk text:short Return; sleep .4; ok "a short password is not even tried" "$(grep -c '^Add' $OUT/mock.log)" 0; shot short
vk BackSpace BackSpace BackSpace BackSpace BackSpace text:wrongpass Return; sleep .25; shot trying; sleep 1; has "WPA password goes to NetworkManager" '^Add Cellar 5G wpa-psk wrongpass$'; has "a wrong one leaves no profile" '^Delete Cellar 5G$'; shot wrong
vk press:BackSpace,1.2 text:correcthorse; sleep .2; shot typed; vk Return; sleep 1.6; ok "the right one connects" "$(grep '^Add' $OUT/mock.log | tail -1)" "Add Cellar 5G wpa-psk correcthorse"; ok "and keeps its profile" "$(grep -c 'Delete Cellar' $OUT/mock.log)" 1; shot joined
clean
