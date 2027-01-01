# How marrow is put together

One process, one thread, one loop in `Shell.run` (`src/shell.blood`). Everything marrow listens to is
a file descriptor: the compositor, Hyprland's events, PipeWire, both D-Buses, the kernel's device
events and the components. The loop sleeps in `poll` until one of them has something to say or a timer
is due, lets each source update the state, and then lays out and paints once, however much happened.

    sources ──> State ──> zones ──> what differs ──> tiles ──> shared memory ──> Hyprland

- **Sources** write to one plain model (`state.blood`) and never draw.
- **Zones.** Each surface is laid out as a list of rectangles, each with a number that stands for what
  it shows. Comparing that list with the last one gives exactly the parts to paint again.
- **Tiles.** The painter (`raster.blood`) works in one tile of 8192 pixels and writes each straight
  into the surface's shared memory. Nothing holds a second copy of a surface.
- **Motion** follows the compositor's frame callbacks: one step for each frame it asks for, and none
  once things have come to rest.
- **The cat** is the only thing that moves over the whole screen, so she works differently. The window
  lies on a surface of its own below hers: first the compositor shows its last picture as it is, then
  marrow bends it in a mapped buffer, eight pixels at a time. A large window is bent at half the
  width and height and scaled up by the compositor, because what limits a frame is how many bytes
  move through memory. Only the parts around its outline that changed are painted, and she herself is
  kept while she waits. That is about 1 ms for most frames and 4 ms at worst, of the 6.9 ms that
  there are at 144 Hz (Ryzen 5 4600H, a window as large as the screen at 1920 × 1080).
- **Services** are asked and never waited for (`dbus.blood`). An answer is one more event.

## The files

| Part | Files in `src/` |
| --- | --- |
| Start and command line | `main` |
| Surfaces, input, actions, the loop | `shell` |
| Bar, sections and pop-ups, shortcuts | `bar`, `panel`, `keys` |
| Wi-Fi, Bluetooth, notifications | `wifi`, `blue`, `notice`, with `services` and `dbus` |
| Sound, Hyprland, the machine itself | `pulse`, `hypr`, `hw` |
| Programs that add to the shell | `component`, and the libraries in `sdk/` |
| Drawing | `raster`, `look`, `type`, `icons`, `font_data` |
| What is left when a section closes | `wound` |
| The cat that eats closed windows, the settings file | `cat`, `settings` |
| Wayland, system calls | `wire`, `sys` |
| Shared state | `state` |
| Design bench, not part of the shell | `shot` |

## Decisions worth knowing

- **No libraries.** Wayland, D-Bus and the PulseAudio protocol are spoken directly, in only the parts
  that are needed. That is most of why marrow is small, and why it may meet a server it does not
  understand.
- **No blur, no transparency on panels.** The compositor does less, and the look does not want them.
- **marrow changes nothing in Hyprland's configuration files.** Two things live in the running
  compositor only: a rule that stops it from animating marrow's own surfaces, and shortcuts turned off
  by hand. Both go with a config reload, after which marrow puts them back.
- **Windows are remembered** (`hypr.blood`), because Hyprland no longer knows where a window was by
  the time it says that it closed.
- **Memory is locked.** The few pages in use are kept from being swapped out, so that the first click
  after a while does not wait for the disk.
- **Passwords** typed into a section go to NetworkManager or BlueZ over D-Bus. marrow does not store
  them.
