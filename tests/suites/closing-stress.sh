# Eighteen closed windows: descriptors, memory, CPU
MUTE=1; . $LIB/env.sh; . $LIB/windows.sh; sleep 2; F=$(fds)
ns() { awk '{print $1}' /proc/$M/schedstat; }
info "before: $(fds) fds, $(mem)"
win
python3 - <<'P'
from watch import *
import subprocess,statistics
L=[];E=[]
for i in range(6):
    p=[subprocess.Popen(['kitty','-o','confirm_os_window_close=0','-o','remember_window_size=no','sh','-c','sleep 90'],stderr=-3) for _ in range(3)]; 
    for _ in range(60):
        if len(json.loads(ask('j/clients')))>=4: break
        time.sleep(.05)
    time.sleep(.25)
    for q in p: q.terminate()
    s,m,a,b=watch(2.1); L.append(a); E.append(b)
print('PASS' if None not in L else 'FAIL','every round was eaten'); print('INFO first seen ms',[round(1000*x) if x else None for x in L],'last seen ms',[round(1000*x) if x else None for x in E])
P
sleep .5; info "after 18 windows: $(fds) fds, $(mem)"; ok 'no descriptor left from windows' "$(fds)" "$F"
win; a=$(ns); shut; sleep 2.2; info "one window closing: $((($(ns)-a)/1000)) us cpu"
for i in $(seq 12); do $MARROW sound; sleep .35; $MARROW close; sleep .45; done; sleep 1.2
info "after 12 sections: $(fds) fds, $(mem)"; ok 'nor from sections' "$(fds)" "$F"; clean
