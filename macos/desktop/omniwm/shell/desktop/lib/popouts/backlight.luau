--!strict
local audio = require("../audio")
local kit = require("../kit")
local theme = require("../theme")

local width = 270

return function(ctx: any): kit.Part
    local brightness = ctx.data.brightness
    local parts = {}
    local several = brightness and #brightness.displays > 1
    for _, display in if brightness then brightness.displays else {} do
        if display.available then
            if several then
                parts[#parts + 1] = kit.section(ctx, width, display.name)
            end
            parts[#parts + 1] = kit.level(ctx, width, {
                key = "brightness-" .. display.id, value = display.value / 100, icon = audio.brightnessIcon(display.value),
                fill = theme.yellow,
                onChange = function(_, to) omniwm.run(`brightness display {display.id} set {math.round(to * 100)}`) end,
            })
        end
    end
    local night = ctx.data.nightShift
    if night and night.available then
        parts[#parts + 1] = kit.canvas({ w = width, h = 24 }, {
            { kit.label(ctx, "Night Shift", { h = 24 }), 4, 0 },
            { kit.toggle("night", night.enabled, if night.enabled then "night-shift off" else "night-shift on"), width - 40, 1 },
        })
    end
    return kit.column(width, 10, parts)
end
