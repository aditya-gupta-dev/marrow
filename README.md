<h1 align="center"><img src="docs/images/marrow.png" width="640" alt="marrow"></h1>

<p align="center">An analog-horror desktop shell for <a href="https://hypr.land">Hyprland</a> on Arch Linux, in one small program.</p>

<p align="center">
  <a href="docs/images/marrow.mp4"><img src="docs/images/marrow.webp" width="960" alt="A film of marrow: the bar, sound, Wi-Fi, Bluetooth, power, volume, notifications, a music player, and a black cat that swallows a window"></a>
  <br>
  <a href="docs/images/marrow.mp4">Watch it at 60 frames a second</a>
</p>

## Features

- **Bar** on every screen: workspaces, window title, clock, processor, memory and battery. It has
  teeth, and drools one thread for each processor core: the longer, the busier.
- **Sound**: outputs, inputs, and every program that plays or listens, each with its own level.
- **Wi-Fi** and **Bluetooth**: see what is in range, join, pair, and type passwords and codes.
- **Power**: battery, screen and keyboard light, power profile.
- **Notifications**: pop-ups with buttons, a list of what you missed, and a switch to hold them back.
- **Your own sections** in [Python, Go or Rust](sdk/README.md). A music player takes about 35 lines.
- **A black cat** that comes up from the bottom of the screen and swallows the windows you close.
  [Her speed, size and place](docs/using.md#the-cat) are up to you, and so is whether she comes at all.
- **Small**: 3.4 MB of memory, a 0.8 MB program, and asleep until something happens. No toolkit, no
  GPU context, no second thread. [Measured](tests/README.md) with one 1920x1080 screen.

## Screenshots

| | |
| --- | --- |
| ![Sound](docs/images/demo/sound.jpg) **Sound**: devices, and every program that plays or listens | ![Wi-Fi](docs/images/demo/wifi.jpg) **Wi-Fi**: known networks first |
| ![Bluetooth](docs/images/demo/bluetooth.jpg) **Bluetooth**: your devices and what is in range | ![Power](docs/images/demo/power.jpg) **Power**: battery, light and power profile |
| ![Pop-ups](docs/images/demo/notifications.jpg) **Pop-ups**: urgent ones in red | ![Notifications](docs/images/demo/list.jpg) **Notifications**: what you missed |
| ![Volume](docs/images/demo/level.jpg) **Volume and light**: shown as they change | ![Music](docs/images/demo/music.jpg) **Your own section**: a music player, and its code |

The networks, devices and messages are made up. The wallpapers are in [wallpapers](wallpapers/README.md),
with where they come from.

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
