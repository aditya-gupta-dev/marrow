-- The compositor the suites run in: one 1920x1080 screen called T1
hl.monitor({ output = "T1", mode = "1920x1080@60", position = "0x0", scale = 1 })
hl.monitor({ output = "", mode = "preferred", position = "4000x0", scale = 1 })
hl.config({
    misc = { disable_hyprland_logo = true, disable_splash_rendering = true, background_color = 0xff2a3036 },
    animations = { enabled = false },
    general = { gaps_out = 14, gaps_in = 6 },
    debug = { disable_logs = false, enable_stdout_logs = true },
    ecosystem = { no_update_news = true, no_donation_nag = true },
})
dofile(os.getenv("LIB") .. "/shortcuts.lua")
hl.monitor({ output = "WAYLAND-1", disabled = true })
