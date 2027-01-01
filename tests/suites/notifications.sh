# Notification pop-ups, their buttons and the D-Bus interface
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
ok "who it is" "$($N.GetServerInformation)" "('marrow', 'marrow', '$($MARROW --version | cut -d' ' -f2)', '1.2')"; info "$($N.GetCapabilities)"
id=$(notify-send -p -a Signal Mara "Did you hear <b>that</b> too? It came from under the stairs again &amp; this time it said my name, twice, slowly, the way mother used to."); sleep .4; ok "a note pops up" "$(open_ notes)" 1
ok "replacing keeps the number" "$(notify-send -p -r $id -a Signal Mara 'It is at the door.')" "$id"; sleep .3; shot one
(notify-send -a Mail -A open=Open -A later="Not now" "New post" "From the house" > /tmp/act) & sleep .4; notify-send -u critical "Battery almost empty" "5% left."; sleep .5; shot three
# newest first: battery (red) 66..160, mail with buttons, Mara
ypos=$(( 66 + 96 + 10 + 10 + 50 + 20 + 15 )); vp move 1580,$ypos click; sleep .4; ok "a button answers its program" "$(cat /tmp/act)" open; shot answered
vp move 1875,86 click; sleep .3; ok "the cross dismisses" "$(grep -c 'NotificationClosed.* 2$' /tmp/sig)" 2; shot crossed
$N.CloseNotification "uint32 $id" >/dev/null; sleep .3; ok "a program can take it back" "$(grep "NotificationClosed $id " /tmp/sig)" "NotificationClosed $id 3"; ok "and the surface goes" "$(open_ notes)" 0
clean
