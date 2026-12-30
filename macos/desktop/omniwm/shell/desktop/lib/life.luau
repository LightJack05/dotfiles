--!strict
-- Lights that run around the frame at the start and when the power supply comes
-- or goes, like life/Pulse.qml. OmniWM moves them by itself.

local kit = require("./kit")
local theme = require("./theme")

local life = {}

-- Two lights that start at the bar, run down both sides of the frame and meet
-- at the bottom
function life.light(ctx: any, color: string)
    local state = ctx.state
    if not state.playful then
        return
    end
    state.lights = (state.lights or 0) + 1
    local id = state.lights
    state.light = { id = id, color = color }
    omniwm.after(1.4, function()
        if state.light and state.light.id == id then
            state.light = nil
        end
    end)
end

local function lights(g: any, light: any): any
    local half, side = g.size.w / 2 - theme.border, g.size.h - g.bar - theme.border
    local way, dots, lag, frames = 2 * half + side, 26, 8, 78
    local bottom = g.size.h - theme.border
    -- Where a dot rests: below the screen
    local restX, restY = g.size.w / 2, g.size.h + 40
    local tree: { [any]: any } = kit.at({ key = "light-" .. light.id, w = g.size.w, h = g.size.h, decorative = true }, 0, 0)
    for index = dots - 1, 0, -1 do
        local right, left, down = {}, {}, {}
        for frame = 0, frames do
            local t = frame / frames
            local eased = if t < 0.5 then 2 * t * t else 1 - (2 - 2 * t) ^ 2 / 2
            local distance = math.max(0, eased * (way + 260) - index * lag)
            local x, y = restX, restY
            if distance < half then
                x, y = g.size.w / 2 + distance, g.bar
            elseif distance < half + side then
                x, y = g.size.w - theme.border, g.bar + distance - half
            elseif distance < way and frame < frames then
                x, y = g.size.w - theme.border - (distance - half - side), bottom
            end
            right[frame + 1], left[frame + 1], down[frame + 1] = x - restX, restX - x, y - restY
        end
        local fade = 1 - index / dots
        local size = if index == 0 then 11 else 2 + 6 * fade
        for name, along in { right = right, left = left } :: { [string]: { number } } do
            tree[#tree + 1] = ui.stack(kit.at({
                key = name .. index, w = size, h = size, radius = size / 2, opacity = fade * fade,
                fill = if index < 2 then theme.lighter(light.color, 1.5) else light.color,
                pulse = { key = "run-" .. light.id, duration = 1.3, dx = along, dy = down },
                if index < 8 then ui.box({ w = 3.4 * size, h = 3.4 * size, radius = 1.7 * size,
                    fill = theme.alpha(light.color, 0.13) }) else nil,
            } :: any, restX - size / 2, restY - size / 2))
        end
    end
    return ui.stack(tree :: any)
end

function life.start(ctx: any)
    -- Hello, once everything is on screen
    omniwm.after(1.2, function() life.light(ctx, theme.accent) end)
end

function life.draw(ctx: any, g: any): any?
    local state, power = ctx.state, ctx.data.power
    if power then
        if state.source and state.source ~= power.source then
            life.light(ctx, if power.source == "battery" then theme.orange else theme.green)
        end
        state.source = power.source
    end
    return if state.light then lights(g, state.light) else nil
end

return table.freeze(life)
