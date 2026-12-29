-- The colors of the shell for OmniWM's own surfaces, such as the launcher.
-- Keep in sync with lib/theme.luau. The desktop is always dark.
local colors = {
    background = "#14151d",
    surface = "#1a1c26",
    elevatedSurface = "#232633",
    highestSurface = "#2d3141",
    foreground = "#eceff8",
    secondaryForeground = "#b3b9ce",
    mutedForeground = "#8d94ad",
    border = "#343849",
    accent = "#4c9dff",
    accentForeground = "#10121a",
    accentContainer = "#2f5688",
    accentContainerForeground = "#eceff8",
    success = "#3ecf7a",
    warning = "#f7b53c",
    error = "#f2566b",
    focus = "#4c9dff",
    badge = "#f2566b",
    red = "#f2566b",
    orange = "#ff8f4a",
    yellow = "#f7b53c",
    green = "#3ecf7a",
    teal = "#2cc9b5",
    cyan = "#33c7de",
    blue = "#4c9dff",
    purple = "#a07bff",
    pink = "#f06fc0",
}

return { light = colors, dark = colors }
