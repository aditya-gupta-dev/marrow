#!/bin/bash
# sandbox.sh SUITE: runs one suite in a Hyprland of its own, which draws to nowhere.
# It sees the disk read-only and has its own home, runtime folder, D-Bus and processes, so it can
# reach neither the desktop it was started from nor the real sound, network and Bluetooth services.
set -u
name=$(basename "$1" .sh)
run=$(mktemp -d "$WORK/run.XXXXXX"); chmod 700 "$run"
mkdir -p "$run/home/.config/hypr" "$run/home/.cache" "$WORK/$name"
cp "$LIB/hyprland.lua" "$run/home/.config/hypr/"
pass=()
for v in TESTS LIB ROOT BUILT WORK MARROW PREFIX GPU; do [ -z "${!v:-}" ] || pass+=(--setenv "$v" "${!v}"); done
# The screenshots show a made-up battery and lights, not those of whoever takes them.
sys=()
case $name in demo*)
    put() { mkdir -p "$(dirname "$run/sys/$1")"; echo "$2" > "$run/sys/$1"; }
    put backlight/panel/brightness 70; put backlight/panel/max_brightness 100
    put power_supply/AC/type Mains; put power_supply/AC/online 0
    put power_supply/BAT/type Battery; put power_supply/BAT/status Discharging; put power_supply/BAT/capacity 66
    put power_supply/BAT/energy_now 42000000; put power_supply/BAT/energy_full 63600000; put power_supply/BAT/energy_full_design 70000000; put power_supply/BAT/power_now 9100000
    put leds/a::kbd_backlight/brightness 2; put leds/a::kbd_backlight/max_brightness 3
    for d in "$run"/sys/*; do [ ! -d "/sys/class/${d##*/}" ] || sys+=(--ro-bind "$d" "/sys/class/${d##*/}"); done ;;
esac
timeout -k 3 "${LIMIT:-60}" bwrap --ro-bind / / --dev-bind /dev /dev --proc /proc ${sys[@]+"${sys[@]}"} \
    --tmpfs /run/user --tmpfs /run/dbus --tmpfs /run/systemd --bind "$run" /run/user/1000 \
    --tmpfs /tmp --ro-bind "$ROOT" "$ROOT" --bind "$WORK" "$WORK" ${PREFIX:+--ro-bind "$PREFIX" "$PREFIX"} \
    --unshare-pid --unshare-ipc --die-with-parent --new-session --clearenv \
    --setenv HOME /run/user/1000/home --setenv USER tester --setenv LOGNAME tester --setenv PATH /usr/bin:/bin --setenv LANG C.UTF-8 \
    --setenv XDG_RUNTIME_DIR /run/user/1000 --setenv XDG_CONFIG_HOME /run/user/1000/home/.config --setenv XDG_CACHE_HOME /run/user/1000/home/.cache \
    --setenv PYTHONDONTWRITEBYTECODE 1 --setenv OUT "$WORK/$name" "${pass[@]}" \
    --setenv HYPRLAND_NO_SD_NOTIFY 1 --setenv HYPRLAND_NO_SD_VARS 1 --setenv HYPRLAND_NO_SD_TARGET 1 --setenv HYPRLAND_NO_CRASHREPORTER 1 --setenv HYPRLAND_HEADLESS_ONLY 1 \
    dbus-run-session -- /bin/bash "$LIB/outer.sh" "$1"
echo "exit=$?"
rm -rf -- "$run"
