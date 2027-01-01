# Sourced with CMD set to a component that has every widget and logs what is done to it
MUTE=1; . $LIB/env.sh; L=$OUT/probe.log; rm -f $L
$CMD $L 2>$OUT/probe.err & P=$!; sleep .8
got() { sleep ${3:-.25}; ok "$1" "$(tail -1 $L)" "$2"; }
vp move 1715,18 click; sleep .5; ok "its icon opens its section" "$(open_ panel)" 1; shot open
vp move 1874,79 click; got switch "on false"
vp move 1650,124 click; got "a row" row; vp move 1650,124 rclick; got "a row, right button" rowalt
vp move 1650,186 click; got "a choice" "pick B"
vp move 1600,226 down sweep 1600,1851,226,226 up; got "a level" "v 0.9"; ok "drags come one at a time at most" "$([ $(grep -c '^v' $L) -lt 200 ] && echo yes)" yes
vp move 1555,267 click; got "a button" "n 1"; vp move 1620,267 click; got "its namesake" second; shot used
vp move 1685,267; sleep .3; shot hover; vp click; got "a button with an icon" next
vp move 1650,312 click; vk text:abc,1 Return; got "a line of text" "text abc,1"; shot typed
vk Escape; sleep .2; vp move 900,700; vk Up; sleep .2; shot keyed
$MARROW probe one; got "a button by name" "n 2"; $MARROW probe nothing 2>/dev/null; ok "no such button" $? 2
$MARROW close; sleep .4; vp move 1715,18 rclick; got "right-click on the icon" baralt; vp scroll -1; got "the wheel on the icon" "barscroll 1"; shot shut
$MARROW quit; sleep .4; ok "it outlives marrow" "$(kill -0 $P && echo yes)" yes; $MARROW 2>>$OUT/marrow.log & M=$!; sleep 3.4
$MARROW probe; sleep .4; ok "and comes back to it" "$(open_ panel)" 1; $MARROW probe one; got "with what it knew" "n 3"
info "$(for p in $P $(pgrep -P $P); do awk '/^Name|^VmRSS|RssAnon/{printf "%s %s ",$1,$2}' /proc/$p/status; done)"
timeout 3 $CMD $OUT/second.log 2>$OUT/second.err; info "second: $? $(tail -1 $OUT/second.err)"
kill $P; sleep .6; ok "the section shuts when it ends" "$(open_ panel) $(pgrep -fc 'sleep 100')" "0 0"; shot gone
ok "nothing was complained about" "$(cat $OUT/marrow.log $OUT/probe.err)" ""
