# Windows stay below the bar; what happens to a closed one
MUTE=1; . $LIB/env.sh; . $LIB/windows.sh
sleep 1.5; F=$(fds); win; win
top() { hyprctl clients -j | python3 -c 'import json,sys; print(min(c["at"][1] for c in json.load(sys.stdin)))'; }
ok 'windows start below the bar, teeth and drool (gap 5)' "$(top)" $((50+5+$(hyprctl getoption general:border_size -j | python3 -c 'import json,sys;print(json.load(sys.stdin)["int"])')))
shot below
lua 'hl.config({general={gaps_out=0,gaps_in=0,border_size=0}})'; sleep .5
ok 'and with no gap at all' "$(top)" 50; shot below0
lua 'hl.config({general={gaps_out=5,gaps_in=4,border_size=1}})'; sleep .5
python3 - <<'P'
from watch import *
w=json.loads(ask('j/activewindow')); ask('dispatch hl.dsp.window.close()')
s,m,a,b=watch(2.3); x,y=w['at']; W,H=w['size']
print('INFO',w['at'],w['size'],s,m,a,b)
g=s[0] if s else (0,)*6
print('PASS' if len(s)==1 and m==1 and g[1]==3 else 'FAIL','one cat, over everything')
print('PASS' if g[3]+g[5]==1080 and g[5]<250 and g[2]>=0 and x+W<=g[2]+g[4]<=1920 else 'FAIL','at the bottom of the screen, and as far to the right as the window')
print('PASS' if a is not None and a<.35 and 1.2<b-a<1.6 else 'FAIL','at once, and gone in a second and a half')
P
win
(sleep .3; grim -o T1 $OUT/bends.png) & (sleep .6; grim -o T1 $OUT/goes-in.png) & (sleep 1; grim -o T1 $OUT/purrs.png) & 
shut; wait %% ; sleep 1
# many at once
for i in 1 2 3 4; do k --class many; sleep .2; done; sleep 1; cl many
python3 - <<'P'
from watch import *
import os,signal
for c in json.loads(ask('j/clients')):
    if c['class']=='many': os.kill(c['pid'],15)
s,m,a,b=watch(2.6); print('INFO many',s,m,a,b); print('PASS' if 2<=m<=3 and b and b<2.4 else 'FAIL','of four at once three get a cat at most')
P
ok 'nothing stays open' "$(fds)" "$F"
ok 'the same descriptors as at the start' "$(fds)" "$F"; mem; clean
