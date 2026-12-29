--!strict
-- Every color, size and animation of the shell. The macOS counterpart of
-- linux/desktop/quickshell/shell/config/Theme.qml.

type Spring = { response: number, bounce: number? }

local theme = {
    -- Surfaces. The frame is translucent and blurs what is behind it. Colors
    -- are #RRGGBBAA, unlike in QML.
    frame = "#14151dae",
    outline = "#ffffff1e",
    raised = "#ffffff14",
    hover = "#ffffff22",

    text = "#eceff8",
    textDim = "#b3b9ce",
    accentText = "#10121a",

    accent = "#4c9dff",
    green = "#3ecf7a",
    teal = "#2cc9b5",
    yellow = "#f7b53c",
    orange = "#ff8f4a",
    red = "#f2566b",
    pink = "#f06fc0",
    purple = "#a07bff",

    -- How far the wallpaper and the windows blur behind the frame
    blur = 40,
    -- Rounds the inner corners where something grows out of the frame.
    blend = 14,

    barHeight = 32,
    border = 4,
    radius = 12,
    radiusSmall = 8,
    padding = 14,

    font = "Adwaita Sans",
    iconFont = "Symbols Nerd Font",
    fontSize = 13,

    -- Things arrive with a bounce and leave without one. The bounce is the
    -- spring closest to Qt's OutBack with 280 ms and an overshoot of 1.3: it
    -- shoots over by 6% and first gets there after 120 ms.
    bounce = { response = 0.25, bounce = 0.33 } :: Spring,
    -- For big things, where the full bounce would shoot too far
    softBounce = { response = 0.32, bounce = 0.2 } :: Spring,
    -- One popout turning into another
    morph = { response = 0.3, bounce = 0.33 } :: Spring,
    leave = { response = 0.17, bounce = 0 } :: Spring,
    -- For colors
    quick = 0.14,
}

-- From blue to red. The way through purple and pink avoids a grey middle.
local heatColors = { theme.accent, theme.purple, theme.pink, theme.orange, theme.red }

-- Color for a load from 0 to 1
function theme.heat(load: number): string
    local place = math.clamp(load, 0, 0.9999) * (#heatColors - 1)
    local index = math.floor(place)
    local from, to, t = heatColors[index + 1], heatColors[index + 2], place - index
    local mixed = "#"
    for at = 2, 6, 2 do
        local a, b = tonumber(string.sub(from, at, at + 1), 16) or 0, tonumber(string.sub(to, at, at + 1), 16) or 0
        mixed ..= string.format("%02x", math.round(a + (b - a) * t))
    end
    return mixed
end

-- A color with another opacity, from 0 to 1
function theme.alpha(color: string, opacity: number): string
    return string.sub(color, 1, 7) .. string.format("%02x", math.round(math.clamp(opacity, 0, 1) * 255))
end

return table.freeze(theme)
