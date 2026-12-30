-- The profile of the desktop shell. Its root draws the bar itself. OmniWM's own
-- workspace bar is clear and empty: it hides the menu bar and reserves the space.
return {
    theme = "desktop",
    leading = {},
    center = {},
    trailing = {},
    workspaceBar = {
        position = "overlappingMenuBar",
        -- barHeight in lib/theme.luau
        height = 32,
        fullWidth = true,
        reserveLayoutSpace = true,
        hideEmptyWorkspaces = false,
        transparentBackground = true,
        backgroundOpacity = 0,
    },
    widgets = {
        desktop = { layout = "frame", playful = true, pip = true, announce = true },
    },
    island = {
        root = "desktop",
        displays = "all",
        sizing = "display",
        fullscreen = "hide",
        drawsSystemStats = true,
        -- Distance of the windows from the edges of the screen: the frame and 4
        -- more, like gaps_out in Hyprland. The bar is 32 high, or as high as the
        -- strip next to the notch, which depends on the scaling of the display.
        -- "add" puts the 4 below whichever is higher.
        room = {
            setting = "layout",
            variants = {
                frame = {
                    top = { base = 4, mode = "add", clear = "menuBar" },
                    left = { base = 8, mode = "total" },
                    right = { base = 8, mode = "total" },
                    bottom = { base = 8, mode = "total" },
                },
            },
        },
    },
}
