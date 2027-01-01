# Tests

    make check test        # types, ownership and unit tests: no screen needed, a few seconds
    tests/run              # the whole shell in a compositor of its own, a few minutes
    tests/run bar wifi     # only these
    tests/run --list       # what there is

## The sandbox

Each suite starts a real Hyprland that draws to nowhere, inside a `bwrap` sandbox with its own home,
processes and D-Bus, and a read-only view of the disk. NetworkManager, BlueZ, the session manager and
power profiles are stand-ins (`lib/services.py`), and sound is a private PipeWire with made-up
devices. So the suites can click through marrow with a virtual pointer and keyboard without touching
your desktop, network or volume.

They need a GPU render node and these packages:

    sudo pacman -S --needed hyprland cage bubblewrap kitty grim jq python-dbus python-gobject \
        pipewire pipewire-pulse wireplumber libpulse libnotify playerctl quickshell go rust

Pictures taken along the way and everything a suite said are in `tests/out/SUITE`.

`tests/run pictures` checks nothing and takes a picture of everything. `tools/screenshots.sh` takes the
README's screenshots again, with the [wallpapers](../wallpapers/README.md) behind them; it also needs
swaybg, neovim, imagemagick, ffmpeg and ttf-jetbrains-mono-nerd.

`tools/film.sh` makes the README's heading and film again. On top of that it needs wf-recorder and a
graphics card that encodes H.264.

## Writing a suite

A suite is a shell script in `suites/`; its first line says what it is about. Source `$LIB/env.sh`,
which starts marrow as process `$M`, and then use `vp` (pointer), `vk` (keyboard), `shot NAME`, and
`ok NAME GOT WANT`. End with `clean`, which fails if marrow complained about anything.

Positions are in pixels on a 1920x1080 screen. The battery and the lights are read from the machine
the suites run on, so on one without a battery or keyboard light the icons sit elsewhere, and suites
that click on them fail.

Suites depend on timing. When one fails, run it alone before looking for the reason in the code.
CI runs the unit tests only, as its machines have no GPU.
