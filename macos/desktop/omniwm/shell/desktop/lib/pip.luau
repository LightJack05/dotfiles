--!strict
-- Pip looks over the lower border every now and then and says something. A
-- smaller relative of the one on Linux: it doesn't visit the panels, eat
-- cookies or play.

local kit = require("./kit")
local lines = require("./pip-lines")
local theme = require("./theme")

local pip = {}

local tint, ink = "#86a8ff", "#1a1d2e"
local width, depth = 84, 50

local function pick(list: { string }): string
    return list[math.random(#list)]
end

-- Runs only if nothing else happened to Pip since.
local function later(ctx: any, seconds: number, run: () -> ())
    local state = ctx.state
    state.pipTimer = (state.pipTimer or 0) + 1
    local timer = state.pipTimer
    omniwm.after(seconds, function()
        if state.pipTimer == timer then
            run()
        end
    end)
end

local function leave(ctx: any)
    ctx.state.pipUp = nil
    pip.wait(ctx)
end

-- Sleeps for some minutes.
function pip.wait(ctx: any)
    later(ctx, math.random(6 * 60, 20 * 60), function()
        if ctx.state.pip then
            pip.visit(ctx)
        else
            pip.wait(ctx)
        end
    end)
end

function pip.visit(ctx: any)
    local media = ctx.data.media
    ctx.state.pipUp = { line = pick(if media and media.playing then lines.music else lines.quips), pokes = 0, mood = "calm" }
    later(ctx, 9, function() leave(ctx) end)
end

local function poke(ctx: any)
    local up = ctx.state.pipUp
    if not up then
        return
    end
    up.pokes += 1
    local dizzy = up.pokes % 4 == 0
    up.mood = if dizzy then "dizzy" else "love"
    up.line = pick(if dizzy then lines.dizzy else lines.purrs)
    later(ctx, 6, function() leave(ctx) end)
end

local function eye(x: number, mood: string)
    if mood == "love" then
        -- Closed, like a smile
        return ui.path(kit.at({ w = 12, h = 7, border = ink, borderWidth = 2.6, fill = 0, d = "M 1 6 Q 6 -1.5 11 6" }, x - 6, 20))
    elseif mood == "dizzy" then
        return ui.path(kit.at({ w = 11, h = 11, border = ink, borderWidth = 2.4, fill = 0, d = "M 1 1 L 10 10 M 10 1 L 1 10" }, x - 5.5, 17))
    end
    return ui.stack(kit.at({ w = 11, h = 13, radius = 5.5, fill = ink, ui.box({ dx = -1.5, dy = -3, w = 4, h = 4, radius = 2, fill = "#ffffff" }) }, x - 5.5, 16))
end

function pip.draw(ctx: any, g: any): { any }
    local up = ctx.state.pipUp
    if not up then
        return {}
    end
    local x, top = g.size.w * 0.78, g.size.h - theme.border - depth
    local c = width / 2
    local function ear(side: number)
        return ui.stack(kit.at({ w = 17, h = 27, radius = 8.5, fill = "#93b2ff", rotate = side * 13,
            ui.box({ w = 7, h = 14, radius = 3.5, fill = theme.alpha(theme.pink, 0.55) }) }, c + side * 20 - 8.5, 0))
    end
    local function cheek(side: number)
        return ui.box(kit.at({ w = 9, h = 5, radius = 2.5, fill = theme.alpha(theme.pink, 0.5) }, c + side * 21 - 4.5, 45))
    end
    local face: { [any]: any } = kit.at({ w = width, h = 50, eye(c - 12, up.mood), eye(c + 12, up.mood) }, 0, 12)
    local body = ui.stack(kit.at({
        key = "pip", w = width, h = depth + 16, cursor = "pointer", onClick = poke,
        appear = { opacity = 1, dy = depth + 20, animate = theme.softBounce }, exit = { opacity = 1, dy = depth + 20, animate = theme.leave },
        pulse = { key = "poke-" .. up.pokes, duration = 0.5, scale = { 0, -0.12, -0.05, 0.07, 0.03, -0.03, 0 } },
        ear(-1), ear(1),
        ui.path(kit.at({ w = width, h = depth + 4, fill = tint,
            d = "M 0 54 Q 9 54 9 45 C 9 1.5 20 0 42 0 C 64 0 75 1.5 75 45 Q 75 54 84 54 Z" }, 0, 12)),
        ui.stack(face :: any), cheek(-1), cheek(1),
        ui.path(kit.at({ w = 10, h = 6, border = ink, borderWidth = 2.2, fill = 0, d = "M 1 1 Q 5 6 9 1" }, c - 5, 45)),
    }, x - c, top - 12))

    local room = 260
    local text = kit.label(ctx, up.line, { size = 12, w = room, lines = 5, weight = "medium" })
    local bubble = ui.stack(kit.at({
        key = "bubble", w = room + 24, h = text.h + 18, radius = theme.radius, fill = "#232633f0", border = theme.outline, borderWidth = 1,
        appear = { opacity = 0, scale = 0.7, delay = 0.2, anchor = { x = 0.5, y = 1 }, animate = theme.bounce },
        exit = { opacity = 0, scale = 0.7, anchor = { x = 0.5, y = 1 }, animate = theme.leave },
        text.node,
    }, math.min(x - (room + 24) / 2, g.size.w - room - 40), top - text.h - 46))
    return { body, bubble }
end

return table.freeze(pip)
