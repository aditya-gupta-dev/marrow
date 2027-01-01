# From Quickshell to marrow

What became of the parts of the Quickshell configuration in
[dots-hyprland](https://github.com/end-4/dots-hyprland) that belong to the core shell. marrow is a new
design and shares no code with it, so this maps what things do, not how they look. Files without a
folder are in `src/`.

## Done

| Quickshell | marrow |
| --- | --- |
| `bar/Bar`, `BarContent`, `BarGroup` | `bar.blood`, `shell.blood` |
| `bar/Workspaces`, `ActiveWindow`, `services/HyprlandData` | `bar.blood`, `hypr.blood` |
| `bar/ClockWidget`, `services/DateTime` | `bar.blood`, `Shell.tick` |
| `bar/Resources`, `services/ResourceUsage` | `bar.blood` (`drips`), `hw.blood` |
| `bar/BatteryIndicator`, `BatteryPopup`, `services/Battery` | `bar.blood`, `panel.blood`, `hw.blood` |
| `bar/HyprlandXkbIndicator` | `hypr.blood`, shown only with more than one layout |
| `services/Audio`, `sidebarRight/volumeMixer` | `pulse.blood`, Sound section |
| `services/Network`, `wifiNetworks` | `wifi.blood`, Wi-Fi section |
| `services/BluetoothStatus`, `bluetoothDevices` | `blue.blood`, Bluetooth section |
| `services/Notifications`, `notificationPopup`, `NotificationUnreadCount` | `notice.blood`, Notifications section and pop-ups |
| `services/Brightness`, `QuickSliders`, keyboard light, power profile | `hw.blood`, `services.blood`, Power section |
| `onScreenDisplay` | `panel.blood` (`draw_osd`) |
| `services/GlobalFocusGrab` | `Shell.toggle` |
| `bar/Media`, `mediaControls` | Not part of the shell: the music component in `sdk/` |

## Partly done

| Quickshell | Missing in marrow |
| --- | --- |
| `services/Battery` | Warns at 20% and 5%, but does not suspend the laptop at 3% |
| `services/Notifications` | No pictures, and the list is not kept after marrow stops |
| `services/Brightness` | The laptop panel only, no external monitors |

## Left out on purpose

The list of every key binding: marrow lists only its own. Also the tray, screenshot
and recording buttons, weather, launcher and overview, lock screen, session menu, polkit, wallpaper,
AI and translation, clipboard history, region tools, dock, overlay, settings, to-do and timer, night
light, game mode, and the `waffle` family.

Those need other programs; see [switching](switching.md).
