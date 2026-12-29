--!strict
local kit = require("../kit")
local theme = require("../theme")

local width = 250

return function(ctx: any): kit.Part
    local power, level = ctx.data.power, ctx.data.battery
    local parts = {}
    if level and power then
        local minutes = if power.source == "ac" then power.full else power.remaining
        local headline = if minutes and minutes > 0 then kit.duration(minutes) .. (if power.source == "ac" then " until full" else " remaining")
            elseif power.charged then "Fully charged" elseif power.source == "ac" then "On AC power" else "On battery"
        local details = `{math.round(level)}%`
        if power.watts then
            details ..= string.format("  ·  %.1f W", math.abs(power.watts))
        end
        if power.health then
            details ..= `  ·  {math.round(power.health)}% health`
        end
        parts[1] = kit.label(ctx, headline, { size = 15, w = width })
        parts[2] = kit.label(ctx, details, { size = 12, w = width, h = 22, color = theme.textDim })
    end
    -- Programs may see the mode, but only the settings can change it.
    local low = power ~= nil and power.lowPower
    parts[#parts + 1] = kit.entry(ctx, width, {
        key = "saver", icon = 0xf032a, iconColor = theme.green, title = "Low power", active = low, fill = theme.green,
        onClick = "battery settings",
    })
    parts[#parts + 1] = kit.entry(ctx, width, {
        key = "balanced", icon = 0xf05d1, iconColor = theme.accent, title = "Automatic", active = not low,
        onClick = "battery settings",
    })
    return kit.column(width, 6, parts)
end
