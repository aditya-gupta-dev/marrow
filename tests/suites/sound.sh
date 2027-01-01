# Sound section, its levels and the volume keys
. $LIB/env.sh
(pacat --client-name=Firefox /dev/zero & pacat --client-name=mpv /dev/zero & parec -d mic --client-name=Discord >/dev/null &) 2>/dev/null; sleep .6
prog() { pactl list $1 | grep -E '^\s*(Mute|Volume|application.name)|application.name =' | tr -d '\n' | grep -oE "Mute: [a-z]+[^%]*% [^\"]*\"$2\"" | grep -oE 'Mute: [a-z]+|[0-9]+%' | tr '\n' ' '; }
vp move 1721,18 click; sleep .6; ok "the speaker icon opens the panel" "$(open_ panel)" 1; shot open
vp move 1600,146 down sweep 1600,1695,146,300 up; sleep .5; ok "dragging sets the output" "$(vol)" "$(pactl get-sink-volume spk | grep -oE '[0-9]+%' | head -1)"; info "dragged to $(vol)"; [ "$(vol)" != 62% ] && echo "PASS the output moved"
vp move 1560,208 click; sleep .5; ok "choosing an output" "$(pactl get-default-sink)" hdmi; shot hdmi
vp move 1560,180 click; sleep .5; ok "and back" "$(pactl get-default-sink)" spk
vp move 1560,275 click; sleep .4; n1="$(pactl list sink-inputs | grep -c 'Mute: yes')"; ok "muting one program" "$n1" 1
vp move 1560,275 click; sleep .4; ok "and letting it speak" "$(pactl list sink-inputs | grep -c 'Mute: yes')" 0
vp move 1800,307 click; sleep .4; ok "one program's level" "$(pactl list sink-inputs | grep -oE '[0-9]+%' | sort -u | wc -l)" 2
vp move 1546,376 click; sleep .4; ok "muting the microphone" "$(pactl get-source-mute mic)" "Mute: yes"
vp move 1700,376 click; sleep .4; ok "a click on its level unmutes it" "$(pactl get-source-mute mic)" "Mute: no"; info "mic $(pactl get-source-volume mic | grep -oE '[0-9]+%' | head -1)"
vp move 1560,477 click; sleep .4; ok "muting a program that listens" "$(pactl list source-outputs | grep -c 'Mute: yes')" 1; shot listen
pkill -x pacat; pkill -x parec; sleep .6; shot silent
vp move 1721,18 rclick; sleep .4; ok "right-click mutes" "$(pactl get-sink-mute spk)" "Mute: yes"
vp move 600,800 click; sleep .5; ok "a click elsewhere closes" "$(open_ panel)" 0
$MARROW volume-up; sleep .3; ok "volume key raises and unmutes" "$(pactl get-sink-mute spk) $(open_ level)" "Mute: no 1"; sleep 1.3; ok "its picture leaves" "$(open_ level)" 0
clean
