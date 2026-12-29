local M = {}

function M.setup()
    local terminal    = "kitty"
    local fileManager = "thunar"
    local browser     = "firefox"
    local lockscreen  = "lock-screen || hyprlock"
    local colorpicker        = "hyprpicker | wl-copy"
    local screenShot         = [[grim -g "$(slurp -d)" - | satty --filename - --actions-on-enter save-to-clipboard --copy-command 'wl-copy' --early-exit]]

    hl.bind("SUPER + B",      hl.dsp.exec_cmd(browser))
    hl.bind("SUPER + Q",      hl.dsp.exec_cmd(terminal))
    hl.bind("SUPER + E",      hl.dsp.exec_cmd(fileManager))
    hl.bind("SUPER + SHIFT + F", hl.dsp.window.float({ action = "toggle" }))
    hl.bind("SUPER + SPACE",  hl.dsp.global("quickshell:apps"))
    hl.bind("SUPER + V",      hl.dsp.global("quickshell:clipboard"))
    hl.bind("SUPER + P",      hl.dsp.global("quickshell:player"))
    hl.bind("SUPER + I",      hl.dsp.global("quickshell:mission-control"))
    hl.bind("SUPER + period", hl.dsp.global("quickshell:emoji"))
    hl.bind("Print",          hl.dsp.exec_cmd(screenShot))
    hl.bind("SUPER + x",      hl.dsp.exec_cmd(colorpicker))

    hl.bind("SUPER + SHIFT + M", hl.dsp.exit())
    hl.bind("SUPER + C",               hl.dsp.window.close())
    hl.bind("SUPER + SHIFT + C",       hl.dsp.window.kill())
    hl.bind("SUPER + backslash",         hl.dsp.exec_cmd(lockscreen))
    hl.bind("SUPER + F",         hl.dsp.window.fullscreen())

    hl.bind("SUPER + CONTROL + H",     hl.dsp.focus({ direction = "l" }))
    hl.bind("SUPER + CONTROL + L",     hl.dsp.focus({ direction = "r" }))
    hl.bind("SUPER + CONTROL + K",     hl.dsp.focus({ direction = "u" }))
    hl.bind("SUPER + CONTROL + J",     hl.dsp.focus({ direction = "d" }))
    hl.bind("SUPER + ALT + H",         hl.dsp.focus({ direction = "l" }))
    hl.bind("SUPER + ALT + L",         hl.dsp.focus({ direction = "r" }))
    hl.bind("SUPER + ALT + K",         hl.dsp.focus({ direction = "u" }))
    hl.bind("SUPER + ALT + J",         hl.dsp.focus({ direction = "d" }))
    hl.bind("SUPER + CONTROL + left",  hl.dsp.focus({ direction = "l" }))
    hl.bind("SUPER + CONTROL + right", hl.dsp.focus({ direction = "r" }))
    hl.bind("SUPER + CONTROL + up",    hl.dsp.focus({ direction = "u" }))
    hl.bind("SUPER + CONTROL + down",  hl.dsp.focus({ direction = "d" }))

    for i = 1, 9 do
        hl.bind("SUPER + " .. i, hl.dsp.focus({ workspace = i }))
    end
    hl.bind("SUPER + 0", hl.dsp.focus({ workspace = 10 }))

    for i = 1, 10 do
        hl.bind("SUPER + F" .. i, hl.dsp.focus({ workspace = 10 + i }))
    end

    for i = 1, 9 do
        hl.bind("SUPER + ALT + " .. i, hl.dsp.focus({ workspace = 20 + i }))
    end
    hl.bind("SUPER + ALT + 0", hl.dsp.focus({ workspace = 30 }))

    for i = 1, 10 do
        hl.bind("SUPER + ALT + F" .. i, hl.dsp.focus({ workspace = 30 + i }))
    end

    for i = 1, 9 do
        hl.bind("SUPER + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
    end
    hl.bind("SUPER + SHIFT + 0", hl.dsp.window.move({ workspace = 10 }))

    for i = 1, 10 do
        hl.bind("SUPER + SHIFT + F" .. i, hl.dsp.window.move({ workspace = 10 + i }))
    end

    for i = 1, 9 do
        hl.bind("SUPER + ALT + SHIFT + " .. i, hl.dsp.window.move({ workspace = 20 + i }))
    end
    hl.bind("SUPER + ALT + SHIFT + 0", hl.dsp.window.move({ workspace = 30 }))

    for i = 1, 10 do
        hl.bind("SUPER + ALT + SHIFT + F" .. i, hl.dsp.window.move({ workspace = 30 + i }))
    end

    hl.bind("SUPER + ALT + S",         hl.dsp.workspace.toggle_special("magic"))
    hl.bind("SUPER + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

    hl.bind("SUPER + ALT + M", hl.dsp.workspace.toggle_special("music"))
    hl.bind("SUPER + ALT + B", hl.dsp.workspace.toggle_special("btop"))
    hl.bind("SUPER + ALT + I", hl.dsp.workspace.toggle_special("intelligence"))

    hl.bind("SUPER + mouse:272", hl.dsp.window.drag(),   { mouse = true })
    hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

    hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("pactl set-sink-volume @DEFAULT_SINK@ +5%"),      { repeating = true })
    hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("pactl set-sink-volume @DEFAULT_SINK@ -5%"),      { repeating = true })
    hl.bind("XF86AudioPlay",         hl.dsp.exec_cmd("playerctl play-pause"),                          { repeating = true })
    hl.bind("XF86AudioNext",         hl.dsp.exec_cmd("playerctl next"),                                { repeating = true })
    hl.bind("XF86AudioPrev",         hl.dsp.exec_cmd("playerctl previous"),                            { repeating = true })
    -- Tells the shell which way the keys above skip, for its track popup.
    hl.bind("XF86AudioNext",         hl.dsp.global("quickshell:media-next"))
    hl.bind("XF86AudioPrev",         hl.dsp.global("quickshell:media-previous"))
    hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),    { repeating = true })
    hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl s 5%+"),                           { repeating = true })
    hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl s 5%-"),                           { repeating = true })

    hl.bind("XF86RFKill",            hl.dsp.global("quickshell:flight-mode"),                          { locked = true })

    hl.bind("SUPER + left",  hl.dsp.focus({ workspace = "-1" }))
    hl.bind("SUPER + right", hl.dsp.focus({ workspace = "+1" }))
    hl.bind("SUPER + h",     hl.dsp.focus({ workspace = "-1" }))
    hl.bind("SUPER + l",     hl.dsp.focus({ workspace = "+1" }))

    hl.bind("SUPER + n", hl.dsp.global("quickshell:notifications"))
end

return M
