# What a closed section leaves, and animations switched off
MUTE=1; . $LIB/env.sh; . $LIB/windows.sh
win
$MARROW sound; sleep .5; shot panel
$MARROW close; (sleep .25; grim -o T1 $OUT/bleed1.png) & (sleep .5; grim -o T1 $OUT/bleed2.png) &
python3 - <<'P'
from watch import *
s,m,a,b=watch(1.9); print('INFO',s,m,a,b)
print('PASS' if len(s)==1 and s[0][1:4]==(2,1920-12-s[0][4],38) and a<.35 and b<1.5 else 'FAIL','a section leaves the teeth wet')
P
ok 'the section itself is gone' "$(open_ panel)" 0
$MARROW sound; sleep .4; $MARROW close; sleep .03; $MARROW sound; sleep .5; ok 'opened again on its way out' "$(open_ panel)" 1; $MARROW close; sleep .3
vp move 1800,18 click >/dev/null 2>&1; sleep .5; info "panel by click: $(open_ panel)"; $MARROW close; sleep .35; vp move 1800,18 click >/dev/null 2>&1; sleep .5; ok 'the bar takes clicks while it bleeds' "$(open_ panel)" 1; $MARROW close; sleep 1.5
# off means off
lua 'hl.config({animations={enabled=false}})'; win; shut; none 'nothing for a window with animations off'
$MARROW sound; sleep .5; $MARROW close; none 'no blood with animations off'
ok 'the same descriptors as at the start' "$(fds)" "$F"; clean
