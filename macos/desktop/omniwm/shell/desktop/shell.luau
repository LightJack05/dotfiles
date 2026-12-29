-- The profile of the desktop shell. Its root draws the bar itself, so OmniWM's
-- own workspace bar is only there to hide the menu bar: a clear strip of 1 pt.
return {
    theme = "desktop",
    leading = {},
    center = {},
    trailing = {},
    workspaceBar = {
        position = "overlappingMenuBar",
        height = 1,
        fullWidth = true,
        reserveLayoutSpace = false,
        hideEmptyWorkspaces = false,
        transparentBackground = true,
        backgroundOpacity = 0,
    },
    widgets = {
        desktop = { layout = "frame", playful = true, pip = true },
    },
    island = {
        root = "desktop",
        displays = "all",
        sizing = "display",
        fullscreen = "hide",
        drawsSystemStats = true,
        -- Distance of the windows from the edges of the screen: the frame (4, and
        -- 32 for the bar) and 4 more, like gaps_out in Hyprland.
        room = {
            setting = "layout",
            variants = {
                frame = {
                    top = { base = 36, mode = "total" },
                    left = { base = 8, mode = "total" },
                    right = { base = 8, mode = "total" },
                    bottom = { base = 8, mode = "total" },
                },
            },
        },
    },
}
