# Using marrow

![The bar](images/bar.png)

## The bar

Click a workspace to go there, and scroll to move along. Scroll over the left half of the bar for
brightness, over the right half for volume. Right-click the speaker or the microphone to mute it, the
bell to hold pop-ups back. Point at something and the bar says what it is, where the window title
usually is.

The bar takes 50 pixels at the top of each screen: 38 for itself and 12 for its teeth and drool, so
nothing of it lies over a window.

## Sections

![The sections](images/sections.png)

Click an icon to open its section, and the icon, anywhere outside or Escape to close it.

- **Sound.** The output and input in use, every device you could switch to, every program that is
  playing and every program that is listening, each with its own level. Click an icon to mute.
- **Wi-Fi.** Known networks first, then the strongest. Click a network to join it and type the
  password if it needs one; click a known one to disconnect or forget it.
- **Bluetooth.** Your devices and what is in range. Codes are shown or asked for in the device's row.
- **Power.** Battery, screen and keyboard light, and the power profile.
- **Notifications.** What programs said, newest first, with their buttons. The switch holds pop-ups
  back; urgent ones still come through.
- **Shortcuts.** Only the shell's own keys: bindings described as `Marrow: ...`, and the keys for
  sound and light. The eye turns one off until marrow restarts and Hyprland reloads its config.

**With the keyboard:** arrows or Tab move, Enter chooses, Left and Right change a level, Escape closes.

## When something closes

![What closing looks like](images/demo/closing.gif)

A section bites shut and bleeds out between the bar's teeth. For a window, a black cat comes up at the
bottom of the screen, opens her mouth, and the window is drawn into it. Neither ever catches a click,
and both are off while Hyprland's animations are. At most three cats come at once; windows smaller
than 120x80 are beneath them.

### The cat

Her settings are in `~/.config/marrow/marrow.conf`. Copy [extras/marrow.conf](../extras/marrow.conf)
there to begin with. A change counts from the next window you close.

    [cat]
    enabled  = on
    speed    = 1
    spawn    = random
    position = 50
    size     = 1

| Setting | |
| --- | --- |
| `enabled` | `on` or `off` |
| `speed` | 2 is twice as fast, 0.5 half as fast; 0.1 to 10 |
| `spawn` | `random`: somewhere else along the bottom each time. `fixed`: always at `position` |
| `position` | For `fixed`: from 0, the left end of the screen, to 100, the right |
| `size` | 2 is twice as large; 0.5 to 3 |

She moves with every frame of your screen, whatever its refresh rate; `speed` changes how long it takes,
not how smooth it is.

`marrow cat` turns her on or off and `marrow cat-spawn` changes between random and fixed. Both write to
that file, and both can be given a key.

While she is on, marrow tells the running Hyprland to keep a closing window in sight for a tenth of a
second instead of playing its own closing animation, so that there is a picture of it to swallow. The
picture stays in memory, and is gone when she is. Your animation comes back when you turn her off or
marrow quits; if marrow is killed, `hyprctl reload` brings it back.

## Actions and keys

`marrow ACTION` asks the running shell to do something. Each action is also offered to Hyprland as a
global shortcut, `marrow:ACTION`, which needs no program to be started and so answers at once:

    hl.bind("SUPER + F2", hl.dsp.global("marrow:wifi"), { description = "Marrow: Wi-Fi" })

| Actions | |
| --- | --- |
| `sound wifi bluetooth power notifications shortcuts` | Open or close a section |
| `volume-up volume-down mute mic-mute` | Sound |
| `light-up light-down key-light-up key-light-down` | Screen and keyboard light |
| `quiet` | Hold or allow pop-ups |
| `cat cat-spawn` | [The cat](#the-cat): on or off, random or fixed |
| `profile` | Next power profile |
| `close quit` | Close the section; stop marrow |

[extras/hyprland-keys.lua](../extras/hyprland-keys.lua) puts the sound and light keys and one shortcut
for each section on marrow. Nothing loads it until you do.

## Notifications and other programs

Only one program can receive notifications. While another one does, marrow listens along and lists
them, without pop-ups. When that program stops, marrow takes over by itself.

![Pop-ups](images/pop-ups.png)

## Environment

The [settings file](#the-cat) is about the cat only. These are for unusual machines and for tests:

| Variable | Instead of |
| --- | --- |
| `MARROW_SYSTEM_BUS` | `/run/dbus/system_bus_socket` |
| `MARROW_RFKILL` | `/dev/rfkill` |
