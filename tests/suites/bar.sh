# Workspaces, shortcuts, keyboard, moving between sections
. $LIB/env.sh
kitty --title kay sh -c 'sleep 60' >/dev/null 2>&1 & sleep 1; 
vp move $((42+21*2+10)),18 click; sleep .5; ok "an eye goes to its workspace" "$(ws)" 3; shot three
vp move $((42+21*2+10)),18 scroll 1; sleep .4; ok "the wheel moves on" "$(ws)" 4; vp move 20,18 scroll -1; sleep .4; ok "and back" "$(ws)" 3
vp move 20,18 rclick; sleep .6; ok "right-click shows the shortcuts" "$(open_ panel)" 1; shot keys
vk super+F10; sleep .3; ok "a shortcut works" "$(ls /tmp/f10 2>/dev/null)" /tmp/f10; rm -f /tmp/f10
# Touch a file is the last of nine rows
vp move 1874,526 click; sleep .5; vk super+F10; sleep .3; ok "turned off it does not" "$(ls /tmp/f10 2>/dev/null)" ""; shot off
vp move 1874,526 click; sleep 1; hyprctl eval 'hl.monitor({ output = "WAYLAND-1", disabled = true })' >/dev/null; sleep .3; vk super+F10; sleep .3; ok "and on again" "$(ls /tmp/f10 2>/dev/null)" /tmp/f10; shot on
$MARROW close; sleep .4; $MARROW power; sleep .5; ok "a section by name" "$(open_ panel)" 1
vk Tab Left; sleep .3; ok "the keyboard reaches the levels" "$(grep -c 'SetBrightness backlight' $OUT/mock.log)" 1; shot focus; vk Down Down Down Down Down Down Return; sleep .4; shot focus2; has "and the choices" 'Set ActiveProfile'
vp move 1777,18 click; sleep .4; ok "the same icon shuts it" "$(open_ panel)" 0; vp move 1749,18 click; sleep .1; vp move 1805,18 click; sleep .5; ok "another icon changes the section" "$(open_ panel)" 1; shot switched
vk super+F9; sleep .3; ok "global shortcut" "$(vol)" 64%; for i in $(seq 13); do $MARROW sound; done; sleep .6; ok "fast toggling" "$(kill -0 $M && echo alive) $(open_ panel)" "alive 1"
info "rules: $(hyprctl layers | grep -c marrow)"
clean
