# Closed windows on a second screen
MUTE=1; . $LIB/env.sh; . $LIB/windows.sh
hyprctl output create headless T2 >/dev/null; sleep .2; hyprctl eval 'hl.monitor({ output = "T2", mode = "1280x800@60", position = "1920x200", scale = 1 })' >/dev/null; sleep 1
ok 'a bar on each screen' "$(open_ bar)" 2
hyprctl dispatch 'hl.dsp.focus({monitor = "T2"})' >/dev/null; sleep .4; win; cl two
python3 - <<'P'
from watch import *
w=json.loads(ask('j/activewindow')); ask('dispatch hl.dsp.window.close()')
s,m,a,b=watch(2.2); x,y=w['at']; W,H=w['size']; print('INFO',w['at'],w['size'],w['monitor'],s)
g=s[0] if s else (0,)*6
print('PASS' if len(s)==1 and g[0]=='T2' and g[3]+g[5]==200+800 and g[2]>=1920 and g[2]+g[4]<=1920+1280 else 'FAIL','on the screen the window was on')
P
win; (sleep .3; hyprctl output remove T2 >/dev/null) & shut; sleep 2.2; ok 'lives through the screen going away under it' "$(kill -0 $M && echo alive) $(open_ bar)" 'alive 1'
clean
