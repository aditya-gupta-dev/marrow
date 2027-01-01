# Which shell a login starts, whatever boot-shell.conf says
MUTE=1; . $LIB/env.sh
$MARROW quit; choice=~/.config/hypr/boot-shell.conf
mkdir -p ~/.config/quickshell/ii
printf 'import Quickshell\nShellRoot { PanelWindow { anchors { top: true; left: true; right: true } implicitHeight: 45 } }\n' > ~/.config/quickshell/ii/shell.qml
running() { echo "$(pgrep -xc marrow) $(pgrep -xc 'qs|quickshell')"; }
# login NAME WANT [SCRIPT] [PROGRAM]: the line from the README, as Hyprland runs it at login
login() {
    hyprctl dispatch "hl.dsp.exec_cmd([==[export MARROW=${4:-$MARROW}; test -x ${3:-$ROOT/switch.sh} && exec ${3:-$ROOT/switch.sh} boot; exec qs -c ii]==])" >/dev/null
    for _ in $(seq 70); do hyprctl layers | grep -qE 'namespace: (marrow-bar|quickshell)' && break; sleep .1; done; sleep .6
    ok "$1" "$(running)" "$2"
}
over() { pkill -x 'marrow|qs|quickshell'; sleep .5; }
printf '# which shell\nshell = marrow   # here\n' > $choice; login 'marrow when it is named' '1 0'; over
login 'Quickshell when marrow does not start' '0 1' $ROOT/switch.sh /bin/false; over
login 'Quickshell when marrow is missing' '0 1' $ROOT/switch.sh /none; over
login 'Quickshell when the script is missing' '0 1' /none; over
echo 'shell = marow' > $choice; login 'Quickshell for a typo' '0 1'; over
rm $choice; login 'Quickshell without the file' '0 1'; over
echo 'shell = quickshell' > $choice; login 'Quickshell when it is named' '0 1'
$ROOT/switch.sh marrow >/dev/null; sleep 1.5; ok 'and it stays gone after a switch' "$(running)" '1 0'
