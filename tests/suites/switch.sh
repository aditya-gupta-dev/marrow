# Going from Quickshell to marrow and back
MUTE=1; . $LIB/env.sh
SW=$ROOT/switch.sh
mkdir -p ~/.config/quickshell/ii ~/.config/illogical-impulse; echo '{"background":{"wallpaperPath":"/nowhere.png"}}' > ~/.config/illogical-impulse/config.json
cat > ~/.config/quickshell/ii/shell.qml <<'Q'
import Quickshell
import Quickshell.Services.Notifications
ShellRoot { NotificationServer {} PanelWindow { anchors { top: true; left: true; right: true } implicitHeight: 45 } }
Q
owner() { busctl --user --address=$DBUS_SESSION_BUS_ADDRESS status org.freedesktop.Notifications 2>/dev/null | sed -n 's/^Comm=//p'; }
bars() { echo "$(open_ bar) $(hyprctl layers | grep -c 'namespace: quickshell')"; }
state() { echo "$(pgrep -xc marrow) $(pgrep -xc 'qs|quickshell') $(pgrep -fc '^/usr/lib/polkit-kde')"; }
kitty -o confirm_os_window_close=0 sh -c 'sleep 90' >/dev/null 2>&1 & sleep .8
info "start: $(bars) | $(state)"
$SW quickshell; sleep 1; ok 'to Quickshell' "$(bars) | $(state)" '0 1 | 0 1 0'; info "notifications: $(owner)"
t=$(date +%s%N); $SW marrow; info "took $((($(date +%s%N)-t)/1000000)) ms"; sleep 1; ok 'to marrow' "$(bars) | $(state | cut -d' ' -f1,2)" '1 0 | 1 0'; info "agent: $(state | cut -d' ' -f3), notifications: $(owner)"; shot switch
ok 'again changes nothing' "$($SW marrow)" 'switch: marrow is already running'
$SW; sleep .8; ok 'no word: back' "$(bars) | $(state)" '0 1 | 0 1 0'; info "notifications: $(owner)"
$SW; sleep .5; ok 'no word: and forth' "$(bars)" '1 0'; $SW quickshell
MARROW=/bin/false $SW marrow; echo "INFO exit $?"; sleep .5; ok 'a marrow that dies brings Quickshell back' "$(bars)" '0 1'
MARROW=/none $SW marrow; ok 'a missing one changes nothing' "$(bars)" '0 1'
ok 'the window is still there' "$(hyprctl clients -j | grep -c '"class": "kitty"')" 1
ls $XDG_RUNTIME_DIR | grep marrow-
