# Coming from Quickshell

`switch.sh`, installed as `marrow-switch`, stops one shell and starts the other. Windows stay as they
are, and if marrow does not come up, Quickshell is started again.

    marrow-switch marrow         # stops Quickshell, starts marrow
    marrow-switch quickshell     # and back
    marrow-switch                # whichever is not running

It expects the Quickshell configuration to be called `ii`, as in
[dots-hyprland](https://github.com/end-4/dots-hyprland); set `qsConfig` if yours has another name.

## Choosing one at login

Put one word in `~/.config/hypr/boot-shell.conf`:

    shell = marrow             # or quickshell

and let Hyprland read it, in place of the line that starts Quickshell
(`~/.config/hypr/hyprland/execs.lua` in dots-hyprland):

    hl.exec_cmd("command -v marrow-switch >/dev/null && exec marrow-switch boot; exec qs -c $qsConfig")

Without that file, with anything else in it, or if marrow fails, Quickshell starts. An update of the
dotfiles may put the old line back. Without installing, use the full path of `switch.sh` instead:

    hl.exec_cmd("test -x /path/to/marrow/switch.sh && exec /path/to/marrow/switch.sh boot; exec qs -c $qsConfig")

## A key for it

    hl.bind("CTRL + SUPER + M", hl.dsp.exec_cmd("marrow-switch"))

## What goes away with Quickshell

Its overview, launcher, sidebars and tray, and the wallpaper, which it draws itself. In dots-hyprland
the launcher, clipboard, lock and session keys fall back to other programs. `marrow-switch` starts
KDE's password window for admin rights (`polkit-kde-agent`), since that was Quickshell's too, and shows
the same wallpaper with `swaybg` if that is installed.

[What became of each part](quickshell.md) lists it all.
