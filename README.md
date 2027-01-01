# marrow

An analog-horror desktop shell for [Hyprland](https://hypr.land) on Arch Linux. A bar with teeth, a
section for each part of the machine, and a notification daemon, in one small program.

[![CI](https://github.com/aditya-gupta-dev/marrow/actions/workflows/ci.yml/badge.svg)](https://github.com/aditya-gupta-dev/marrow/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-dc3528)](LICENSE)

## Screenshots

![A terminal below the bar](docs/images/demo/desktop.jpg)

A section and then a window close:

![A section bleeds from the bar; a black cat swallows a window](docs/images/demo/closing.gif)

| | |
| --- | --- |
| ![Sound](docs/images/demo/sound.jpg) **Sound**: devices, and every program that plays or listens | ![Wi-Fi](docs/images/demo/wifi.jpg) **Wi-Fi**: known networks first |
| ![Bluetooth](docs/images/demo/bluetooth.jpg) **Bluetooth**: your devices and what is in range | ![Power](docs/images/demo/power.jpg) **Power**: battery, light and power profile |
| ![Pop-ups](docs/images/demo/notifications.jpg) **Pop-ups**: urgent ones in red | ![Notifications](docs/images/demo/list.jpg) **Notifications**: what you missed |
| ![Volume](docs/images/demo/level.jpg) **Volume and light**: shown as they change | ![Music](docs/images/demo/music.jpg) **Your own section**: a music player, and its code |

The networks, devices and messages are made up. The wallpapers are in [wallpapers](wallpapers/README.md),
with where they come from.

## What it does

- **Bar** on every screen: workspaces, window title, clock, processor, memory, battery, and an icon
  for each section. The bar drools one thread for each processor core: the longer, the busier.
- **Sound**: outputs, inputs, and every program that is playing or listening, each with its own level.
- **Wi-Fi** and **Bluetooth**: what is in range, joining, pairing, passwords and codes.
- **Power**: battery, screen and keyboard light, power profile.
- **Notifications**: pop-ups with buttons, a list, and a switch to hold them back.
- **Your own sections**, in [Python, Go or Rust](sdk/README.md). A music player takes about 35 lines.
- **Nothing just closes**: a black cat comes up at the bottom of the screen and swallows the window,
  as smoothly as your screen can show it, and a section bleeds from the bar's teeth. [Her speed, size
  and place](docs/using.md#the-cat) are up to you, and so is whether she comes at all.

It is small because it does little else. There is no toolkit, no GPU context and no second thread: it
speaks Wayland itself, draws with the CPU, and sleeps until something happens.

| | |
| --- | --- |
| Memory | 3.4 MB resident, of which about 1 MB is its own |
| Processor when nothing happens | 3.5 ms in 24 seconds |
| Program | 0.8 MB, needs nothing but glibc |

Measured with one 1920x1080 screen; see [tests](tests/README.md) for how.

## Install

You need Arch Linux on x86-64 and Hyprland with its Lua configuration (tested with 0.57). Each
section uses the service it is about, if that is there: PipeWire with `pipewire-pulse`,
NetworkManager, BlueZ, `power-profiles-daemon`.

marrow is written in [Blood](https://blood-lang.org), which has to be installed to build it. Blood is
young and changes quickly, so use the version marrow is made with:

    curl -fsSL https://blood-lang.org/install.sh | sh -s -- --version 0.0.30
    export PATH="$HOME/.blood/bin:$PATH"

Then:

    git clone https://github.com/aditya-gupta-dev/marrow
    cd marrow
    make
    sudo make install

Or make a package with the [PKGBUILD](packaging/arch/PKGBUILD): `cd packaging/arch && makepkg -si`.

## Use

    marrow                 # start it
    marrow wifi            # open or close a section
    marrow volume-up       # do something
    marrow quit            # stop it
    marrow --help          # everything it can be asked

To start it at login, add this to your Hyprland configuration:

    hl.on("hyprland.start", function() hl.exec_cmd("marrow") end)

- [Using marrow](docs/using.md): the sections, keys, and settings
- [Coming from Quickshell](docs/switching.md): swapping between the two, and choosing one at login
- [Your own sections](sdk/README.md)

## What it cannot do

- Run on anything but Hyprland.
- Join company or school Wi-Fi (802.1X) or WEP networks that are not saved yet.
- Show letters its two typefaces lack, such as Chinese or Japanese; a drop stands in for them.
- Type passwords beyond the first keyboard layout's plain characters.
- Be your launcher, tray, lock screen or wallpaper. Use other programs for those.

## Taking part

[CONTRIBUTING.md](CONTRIBUTING.md) explains how to build, test and change marrow, and
[docs/architecture.md](docs/architecture.md) how it is put together. Report security problems
[privately](SECURITY.md).

## License

[MIT](LICENSE). The program contains parts of [Overpass](https://github.com/RedHatOfficial/Overpass)
and [VT323](https://fonts.google.com/specimen/VT323), under the
[Open Font License](licenses/), and of Blood's standard library, under the MIT License.
