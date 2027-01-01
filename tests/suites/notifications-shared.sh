# Another notification daemon keeps its place until it stops
MUTE=1
cat > /tmp/other.py <<'P'
import dbus,dbus.service,dbus.mainloop.glib
from gi.repository import GLib
dbus.mainloop.glib.DBusGMainLoop(set_as_default=True); b=dbus.SessionBus(); I='org.freedesktop.Notifications'; n=dbus.service.BusName(I,b)
class S(dbus.service.Object):
    c=0
    @dbus.service.method(I,in_signature='susssasa{sv}i',out_signature='u')
    def Notify(s,a,r,i,t,b,c,h,e): s.c+=1; print('other got',t,flush=True); return s.c
    @dbus.service.method(I,out_signature='as')
    def GetCapabilities(s): return ['body']
    @dbus.service.method(I,out_signature='ssss')
    def GetServerInformation(s): return 'other','o','1','1.2'
S(b,'/org/freedesktop/Notifications'); GLib.MainLoop().run()
P
BEFORE='python3 /tmp/other.py > /tmp/other 2>&1 & O=$!; sleep .6'
. $LIB/env.sh
who() { gdbus call --session --dest org.freedesktop.Notifications --object-path /org/freedesktop/Notifications --method org.freedesktop.Notifications.GetServerInformation; }
ok "the daemon that is there keeps its place" "$(who)" "('other', 'o', '1', '1.2')"
notify-send -a Signal Mara "for the other one"; sleep .4; ok "it gets the note" "$(cat /tmp/other)" "other got Mara"; ok "marrow does not pop it up" "$(open_ notes)" 0
$MARROW notifications; sleep .6; shot overheard; $MARROW close
kill $O; sleep .5; ok "marrow takes over when it stops" "$(who)" "('marrow', 'marrow', '$($MARROW --version | cut -d' ' -f2)', '1.2')"; notify-send Now "from marrow"; sleep .4; ok "and pops up" "$(open_ notes)" 1; shot mine
clean
