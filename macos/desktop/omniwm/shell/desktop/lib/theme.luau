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
    saturation = 1.2,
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

local function channels(color: string): { number }
    local list = { 0, 0, 0, 255 }
    for index = 1, (#color - 1) // 2 do
        list[index] = tonumber(string.sub(color, 2 * index, 2 * index + 1), 16) or 0
    end
    return list
end

local function hex(list: { number }): string
    local color = "#"
    for index = 1, if list[4] < 255 then 4 else 3 do
        color ..= string.format("%02x", math.clamp(math.round(list[index]), 0, 255))
    end
    return color
end

-- A color on the way from one to another
function theme.mix(from: string, to: string, t: number): string
    local a, b = channels(from), channels(to)
    for index = 1, 4 do
        a[index] += (b[index] - a[index]) * t
    end
    return hex(a)
end

-- Like Qt.lighter: what is too bright already gets paler. Darker below 1.
function theme.lighter(color: string, factor: number): string
    local list = channels(color)
    local value = math.max(list[1], list[2], list[3], 1)
    local saturation = 1 - math.min(list[1], list[2], list[3]) / value
    local bright = value * factor
    local paler = math.max(0, saturation - math.max(0, bright / 255 - 1))
    for index = 1, 3 do
        local share = if saturation > 0 then (1 - list[index] / value) / saturation else 0
        list[index] = math.min(255, bright) * (1 - paler * share)
    end
    return hex(list)
end

-- Color for a load from 0 to 1
function theme.heat(load: number): string
    local place = math.clamp(load, 0, 0.9999) * (#heatColors - 1)
    local index = math.floor(place)
    return theme.mix(heatColors[index + 1], heatColors[index + 2], place - index)
end

-- A color with another opacity, from 0 to 1
function theme.alpha(color: string, opacity: number): string
    return string.sub(color, 1, 7) .. string.format("%02x", math.round(math.clamp(opacity, 0, 1) * 255))
end

return table.freeze(theme)
