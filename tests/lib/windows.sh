# Sourced by the suites that open and close windows; animations and narrow gaps on
export PYTHONPATH=$LIB
lua() { hyprctl eval "$1" >/dev/null; }
fds() { ls /proc/$M/fd | wc -l; }
lua 'hl.config({animations={enabled=true}, general={gaps_out=5,gaps_in=4}}); hl.curve("a",{type="bezier",points={{0.3,0},{0.8,0.15}}}); hl.animation({leaf="windowsOut",enabled=true,speed=2,bezier="a",style="popin 90%"}); hl.animation({leaf="fadeOut",enabled=true,speed=2,bezier="a"})'
lua 'hl.window_rule({match={class="small"}, float=true, size={"100","60"}})'; lua 'hl.window_rule({match={class="float"}, float=true, size={"800","500"}, move={"300","400"}})'
k() { kitty -o confirm_os_window_close=0 -o remember_window_size=no -o background=#20262c "$@" sh -c 'sleep 90' >/dev/null 2>&1 & }
win() { k "$@"; sleep .9; }
shut() { hyprctl dispatch 'hl.dsp.window.close()' >/dev/null; }
none() { python3 -c 'from watch import *; s,*_=watch(.8); print("FAIL" if s else "PASS","'"$1"'",s or "")'; }
go() { hyprctl dispatch "hl.dsp.focus({workspace = $1})" >/dev/null; sleep .4; }
cl() { info "$1: $(hyprctl clients -j | python3 -c 'import json,sys; print([(c["class"],c["workspace"]["id"],c["visible"],c["at"],c["size"]) for c in json.load(sys.stdin)])') ws $(ws)"; }
sleep .3; F=$(fds)
