#!/bin/bash
# Cage's only client: starts Hyprland, waits for it, and runs the suite in it.
unset LD_PRELOAD LD_LIBRARY_PATH WLR_BACKENDS WLR_RENDERER WLR_RENDER_DRM_DEVICE AQ_DRM_DEVICES
outer=$WAYLAND_DISPLAY
Hyprland --config "$HOME/.config/hypr/hyprland.lua" > "$OUT/hyprland.log" 2>&1 & hypr=$!
for _ in $(seq 80); do
    instance=$(find "$XDG_RUNTIME_DIR/hypr" -mindepth 1 -maxdepth 1 -printf '%f\n' 2>/dev/null | head -1)
    display=$(find "$XDG_RUNTIME_DIR" -name 'wayland-*' ! -name '*.lock' ! -name "$outer" -printf '%f\n' | head -1)
    [ -n "$display" ] && [ -S "$XDG_RUNTIME_DIR/hypr/$instance/.socket.sock" ] && break
    sleep .1
done
export WAYLAND_DISPLAY=$display HYPRLAND_INSTANCE_SIGNATURE=$instance
if [ -z "$display" ]; then echo "FAIL Hyprland did not start; see $OUT/hyprland.log"; else
    hyprctl output create headless T1 >/dev/null; sleep .3
    bash "$1"
fi
kill $hypr 2>/dev/null; sleep .2; kill -9 $hypr 2>/dev/null; exit 0
