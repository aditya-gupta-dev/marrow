-- The keys a desktop usually has for sound and light, which marrow lists, and two of its own
hl.bind("XF86MonBrightnessUp", hl.dsp.no_op())
hl.bind("XF86MonBrightnessDown", hl.dsp.no_op())
hl.bind("XF86AudioRaiseVolume", hl.dsp.no_op())
hl.bind("XF86AudioLowerVolume", hl.dsp.no_op())
hl.bind("XF86AudioMute", hl.dsp.no_op())
hl.bind("ALT + XF86AudioMute", hl.dsp.no_op())
hl.bind("XF86AudioMicMute", hl.dsp.no_op())
hl.bind("SUPER + F9", hl.dsp.global("marrow:volume-up"), { description = "Marrow: Volume up" })
hl.bind("SUPER + F10", hl.dsp.exec_cmd("touch /tmp/f10"), { description = "Marrow: Touch a file" })
-- None of these belongs to the shell, so none of them may be listed
hl.bind("SUPER + Return", hl.dsp.no_op(), { description = "App: Terminal" })
hl.bind("SUPER + Q", hl.dsp.no_op(), { description = "Window: Close" })
hl.bind("SUPER + Tab", hl.dsp.no_op())
for i = 1, 9 do hl.bind("SUPER + " .. i, hl.dsp.no_op()) end
