# Windows nobody saw leave nothing
MUTE=1; . $LIB/env.sh; . $LIB/windows.sh
win --class base
go 2; k --class away; AWAY=$!; sleep .9; go 1; kill $AWAY; none 'none for a window nobody saw'
win --class small; cl small; kill $!; none 'none for a tiny window'
win --class float; cl float; (sleep .9; grim -o T1 $OUT/float.png) & shut
python3 - <<'P'
from watch import *
s,m,a,b=watch(2.2); print('INFO',s); print('PASS' if len(s)==1 else 'FAIL','a floating window leaves one')
P
# closed while something else fills the screen over it
win --class under; U=$!; win --class top; hyprctl dispatch 'hl.dsp.window.fullscreen()' >/dev/null; sleep .4; cl full; kill $U; none 'none for a window behind a full-screen one'
ok 'the same descriptors as at the start' "$(fds)" "$F"; clean
