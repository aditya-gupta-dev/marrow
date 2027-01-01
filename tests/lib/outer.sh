#!/bin/bash
# Inside the sandbox: cage draws to no screen, and Hyprland runs as its only window.
ulimit -c 0
export WLR_BACKENDS=headless WLR_RENDERER=gles2 WLR_RENDER_DRM_DEVICE=$GPU WLR_LIBINPUT_NO_DEVICES=1 AQ_DRM_DEVICES=
[ -z "${PREFIX:-}" ] || export LD_LIBRARY_PATH=$PREFIX/usr/lib
LD_PRELOAD=$BUILT/shim.so "${PREFIX:-}/usr/bin/cage" -- /bin/bash "$LIB/inner.sh" "$1" 2> "$OUT/cage.log"
