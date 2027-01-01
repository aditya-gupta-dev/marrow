# How long pop-ups stay, holding them back, the list
MUTE=1; . $LIB/env.sh
cat > /tmp/listen.py <<'P'
import dbus,dbus.mainloop.glib,sys
from gi.repository import GLib
dbus.mainloop.glib.DBusGMainLoop(set_as_default=True); b=dbus.SessionBus()
for n in ('NotificationClosed','ActionInvoked'): b.add_signal_receiver(lambda *a,n=n: print(n,*a,flush=True),n,'org.freedesktop.Notifications')
GLib.MainLoop().run()
P
python3 /tmp/listen.py > /tmp/sig 2>&1 & sleep .5
N="gdbus call --session --dest org.freedesktop.Notifications --object-path /org/freedesktop/Notifications --method org.freedesktop.Notifications"
notify-send -t 700 Short "gone soon"; sleep .3; a=$(open_ notes); sleep .9; ok "a note leaves when its time is up" "$a $(open_ notes)" "1 0"
notify-send -t 700 Held "being read"; sleep .2; vp move 1700,100; vp move 1700,100 hold & H=$!; sleep 1.4; ok "it waits while it is read" "$(open_ notes)" 1; kill $H; vp move 600,600; sleep 3; ok "and goes after" "$(open_ notes)" 0
$MARROW quiet; notify-send Quiet "do not pop"; sleep .3; ok "held back while quiet" "$(open_ notes)" 0; notify-send -u critical Urgent "still pops"; sleep .3; ok "unless it is urgent" "$(open_ notes)" 1; $MARROW quiet
$MARROW notifications; sleep .6; shot list; ok "the list opens over a pop-up, which goes" "$(open_ panel) $(open_ notes)" "1 0"; for i in $(seq 9); do notify-send -a App$i "Note $i" "Line of text number $i that goes on for a little while so that it wraps around"; done; sleep .6; shot beside; ok 'and nothing pops up beside it' "$(open_ notes)" 0
vp move 1700,500 scroll 12; sleep .5; shot scrolled; vp move 1700,500 scroll 60; sleep .5; shot bottom
$MARROW close; sleep 7; $MARROW notifications; sleep .6; shot seen; n=$(grep -c NotificationClosed /tmp/sig); vp move 600,900; sleep .2; vk Up Return; sleep .6; shot cleared; ok "clear all tells every program" "$(( $(grep -c NotificationClosed /tmp/sig) - n ))" 13
ok "garbage is refused" "$($N.Notify 1 2>&1 | grep -c Error)" 1; ok "still alive" "$(kill -0 $M && echo yes)" yes
clean
