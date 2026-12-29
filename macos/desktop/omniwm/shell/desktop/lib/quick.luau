--!strict
-- The quick settings, for the notification panel and Mission Control
local kit = require("./kit")
local network = require("./network")
local theme = require("./theme")

local quick = {}

type Tile = { key: string, icon: number, title: string, subtitle: string, active: any, tint: string?, onClick: any }

local function tile(ctx: any, width: number, compact: boolean, t: Tile): kit.Part
    local height = 54
    local color = if t.active then theme.accentText else theme.text
    local left = if compact then 38 else 48
    local room = width - left - (if compact then 5 else 10)
    local texts = kit.column(room, 0, {
        kit.label(ctx, t.title, { w = room, size = if compact then 12 else theme.fontSize, color = color }),
        kit.label(ctx, t.subtitle, { w = room, size = 11, color = if t.active then theme.accentText else theme.textDim }),
    })
    local tint = t.tint or theme.accent
    return kit.canvas({
        key = "tile-" .. t.key, w = width, h = height, radius = theme.radius, cursor = "pointer",
        fill = if t.active then tint else theme.raised, hover = if t.active then theme.alpha(tint, 0.88) else theme.hover,
        animate = theme.quick, hoverAnimate = theme.quick, pressScale = 0.95, pressAnimate = theme.bounce, onClick = t.onClick,
    }, {
        { kit.icon(t.icon, { size = 20, w = 22, h = 26, color = color }), if compact then 9 else 14, (height - 26) / 2 },
        { texts, left, (height - texts.h) / 2 },
    })
end

function quick.tiles(ctx: any, width: number, options: { compact: boolean?, playful: boolean? }): kit.Part
    local data: any = ctx.data
    local compact = options.compact == true
    local tileWidth = (width - 8) / 2
    local tiles: { Tile } = {}

    -- macOS only lets its own settings switch these.
    local link = network.state(ctx)
    local wifi = data.wifi
    if wifi then
        tiles[#tiles + 1] = { key = "wifi", icon = if wifi.power then 0xf05a9 else 0xf05aa, title = "Wi-Fi", subtitle = link.name,
            active = wifi.power, onClick = "wifi settings" }
    end
    local bluetooth = data.bluetooth
    if bluetooth then
        local names = {}
        for _, device in bluetooth.devices do
            if device.connected then
                names[#names + 1] = device.name
            end
        end
        tiles[#tiles + 1] = { key = "bluetooth", icon = if bluetooth.power then 0xf00af else 0xf00b2, title = "Bluetooth",
            subtitle = if not bluetooth.power then "Off" elseif #names > 1 then `{#names} devices` else names[1] or "Not connected",
            active = bluetooth.power, onClick = "bluetooth settings" }
    end
    tiles[#tiles + 1] = { key = "focus", icon = 0xf009b, title = "Do not disturb", subtitle = "Focus settings", tint = theme.purple,
        onClick = "focus settings" }
    if data.battery then
        local low = data.power ~= nil and data.power.lowPower
        tiles[#tiles + 1] = { key = "power", icon = if low then 0xf032a else 0xf05d1, title = "Power mode",
            subtitle = if low then "Low power" else "Automatic", active = low, tint = theme.green, onClick = "battery settings" }
    end
    local awake = data.awake
    if awake then
        tiles[#tiles + 1] = { key = "awake", icon = 0xf0176, title = "Stay awake", subtitle = if awake.on then "On" else "Off", active = awake.on,
            tint = theme.orange, onClick = if awake.on then "session awake off" else "session awake on" }
    end
    tiles[#tiles + 1] = { key = "wallpaper", icon = 0xf0e09, title = "Next wallpaper", subtitle = "From ~/Wallpapers",
        onClick = function() omniwm.invokeFlexCommand("Next wallpaper") end }
    if options.playful then
        local playful, pip = ctx.state.playful, ctx.state.pip
        tiles[#tiles + 1] = { key = "jelly", icon = 0xf0674, title = "Jelly", subtitle = if playful then "Things wobble" else "Off",
            active = playful, tint = theme.pink, onClick = function(next)
                next.state.playful = not next.state.playful
                omniwm.store.set("playful", next.state.playful)
            end }
        tiles[#tiles + 1] = { key = "pip", icon = 0xf02a0, title = "Pip", subtitle = if pip then "Drops by" else "Asleep",
            active = pip, tint = theme.yellow, onClick = function(next)
                next.state.pip = not next.state.pip
                omniwm.store.set("pip", next.state.pip)
            end }
    end

    local items = {}
    for index, t in tiles do
        items[index] = { tile(ctx, tileWidth, compact, t), ((index - 1) % 2) * (tileWidth + 8), ((index - 1) // 2) * 62 }
    end
    return kit.canvas({ w = width, h = math.ceil(#tiles / 2) * 62 - 8 }, items)
end

return table.freeze(quick)
