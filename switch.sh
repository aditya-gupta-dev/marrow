#!/bin/sh
# Swaps the running shell, and back.
#     ./switch.sh marrow        stops Quickshell and starts marrow
#     ./switch.sh quickshell    stops marrow and starts Quickshell
#     ./switch.sh               whichever is not running
#     ./switch.sh boot          at login: whichever ~/.config/hypr/boot-shell.conf names
# Windows are not touched. If marrow does not come up, Quickshell is started again.
# Installed, this is called marrow-switch.
# qsConfig   the Quickshell configuration to stop and start, "ii" by default
# MARROW     the program to start, by default the one built here or installed next to this script
here=$(dirname "$(readlink -f "$0")")
marrow=${MARROW:-$here/out/marrow}
[ -n "${MARROW:-}" ] || [ -x "$marrow" ] || marrow=$here/marrow
conf=${qsConfig:-ii}
run=${XDG_RUNTIME_DIR:?}
agent=/usr/lib/polkit-kde-authentication-agent-1

choice=${XDG_CONFIG_HOME:-$HOME/.config}/hypr/boot-shell.conf
# How often to give marrow another two seconds, as long as it has not stopped.
patience=2

say() { echo "switch: $*"; }
die() { echo "switch: $*" >&2; exit 1; }
# Hyprland starts it, so it does not end with the terminal this was typed in.
start() { [ "$(hyprctl dispatch "hl.dsp.exec_cmd([==[$1]==])")" = ok ] || say "Hyprland would not start: $1"; }
qs_up() { qs list -c "$conf" 2>/dev/null | grep -q 'Process ID'; }
marrow_up() { hyprctl layers | grep -q 'namespace: marrow-bar'; }
# wait_for SECONDS COMMAND...
wait_for() { n=$(($1 * 10)); shift; while [ $n -gt 0 ]; do "$@" && return 0; n=$((n - 1)); sleep 0.1; done; return 1; }
came_up() {
    for _ in $(seq $patience); do
        wait_for 2 marrow_up && return 0
        pgrep -x "$(basename "$marrow")" >/dev/null || return 1
    done
    return 1
}
qs_down() { ! qs_up; }
marrow_down() { ! marrow_up; }

# What Quickshell does besides the bar: the password window for admin rights, and the wallpaper.
helpers_on() {
    if [ -x $agent ] && ! pgrep -f "^$agent" >/dev/null; then start $agent; : > "$run/marrow-agent"; fi
    wall=$(jq -r '.background.wallpaperPath // empty' "${XDG_CONFIG_HOME:-$HOME/.config}/illogical-impulse/config.json" 2>/dev/null)
    if [ -f "$wall" ] && command -v swaybg >/dev/null && ! pgrep -x swaybg >/dev/null; then start "swaybg -m fill -i '$wall'"; : > "$run/marrow-wallpaper"; fi
}
# Only what was started here.
helpers_off() {
    [ -e "$run/marrow-agent" ] && pkill -f "^$agent"
    [ -e "$run/marrow-wallpaper" ] && pkill -x swaybg
    rm -f "$run/marrow-agent" "$run/marrow-wallpaper"
}

to_quickshell() {
    "$marrow" quit >/dev/null 2>&1
    wait_for 3 marrow_down || die "marrow is still running"
    helpers_off
    qs_up || start "qs -c $conf"
    wait_for 8 qs_up || die "Quickshell did not start; try: qs -c $conf"
    say "Quickshell is running"
}

to_marrow() {
    [ -x "$marrow" ] || die "$marrow is missing; run make first"
    marrow_up && ! qs_up && { say "marrow is already running"; return; }
    qs_up && { qs kill -c "$conf" >/dev/null 2>&1; wait_for 5 qs_down || die "Quickshell would not stop; nothing was changed"; }
    marrow_up || start "$marrow 2> $run/marrow.log"
    if ! came_up; then
        say "marrow did not start: $(tail -n 1 "$run/marrow.log" 2>/dev/null)"
        to_quickshell
        exit 1
    fi
    helpers_on
    say "marrow is running; $0 quickshell goes back"
}

# Anything but a plain "marrow" means Quickshell, started just as it always was.
if [ "${1:-}" = boot ]; then
    want=$(sed 's/#.*//' "$choice" 2>/dev/null | tr -d ' \t\r"' | tr '[:upper:]' '[:lower:]' | grep . | tail -n 1)
    [ "${want#*=}" = marrow ] && [ -x "$marrow" ] || exec qs -c "$conf"
    # The disk is busy while everything starts at once.
    patience=8
    wait_for 10 hyprctl version >/dev/null 2>&1
    to_marrow
    exit 0
fi

hyprctl version >/dev/null 2>&1 || die "this has to be run inside Hyprland"
case ${1:-} in
    marrow) to_marrow ;;
    quickshell) to_quickshell ;;
    '') if marrow_up; then to_quickshell; else to_marrow; fi ;;
    *) die "say marrow or quickshell" ;;
esac
