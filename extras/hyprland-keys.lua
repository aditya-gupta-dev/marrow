-- Optional. Gives the sound and light keys, and one shortcut for each section, to marrow.
-- Not loaded by anything until you add this to the end of ~/.config/hypr/hyprland.lua, with the
-- path this file has on your machine:
--     dofile("/usr/local/share/marrow/hyprland-keys.lua")
-- These keys go straight to marrow without starting a program, so they do nothing while it is not
-- running. Take the line out again and reload to get the old behaviour back.

local function give(key, action, text, flags)
    flags = flags or {}
    flags.description = "Marrow: " .. text -- marrow's shortcut list shows what starts with this
    hl.unbind(key) -- otherwise the old binding would fire as well, and every step would count twice
    hl.bind(key, hl.dsp.global("marrow:" .. action), flags)
end

give("XF86AudioRaiseVolume", "volume-up", "Volume up", { locked = true, repeating = true })
give("XF86AudioLowerVolume", "volume-down", "Volume down", { locked = true, repeating = true })
give("XF86AudioMute", "mute", "Mute the speakers", { locked = true })
give("XF86AudioMicMute", "mic-mute", "Mute the microphone", { locked = true })
give("XF86MonBrightnessUp", "light-up", "Screen brighter", { locked = true, repeating = true })
give("XF86MonBrightnessDown", "light-down", "Screen darker", { locked = true, repeating = true })
give("SUPER + F1", "sound", "Sound")
give("SUPER + F2", "wifi", "Wi-Fi")
give("SUPER + F3", "bluetooth", "Bluetooth")
give("SUPER + F4", "power", "Power and light")
give("SUPER + F5", "notifications", "Notifications")
give("SUPER + F6", "quiet", "Hold or allow pop-ups")
