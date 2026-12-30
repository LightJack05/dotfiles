--!strict
-- Pip lives in the frame. It peeks out of any side of it, and visits the panels
-- while they are open. This file puts it in its place; the others in this folder
-- are its behavior, its looks and what it reacts to.
--
-- OmniWM does the moving: the script only runs for a blink, a letter or a new
-- mood, and not at all while Pip is away.

local behavior = require("./behavior")
local body = require("./body")
local bubble = require("./bubble")
local kit = require("../kit")
local knock = require("./knock")
local touch = require("./touch")

local public = {
    wait = behavior.wait, visit = behavior.visit, host = behavior.host, toggle = behavior.toggle,
    doors = knock.doors,
}

export type Place = behavior.Place

local turns: { [string]: number } = { bottom = 0, top = 180, left = 90, right = -90 }

-- Where Pip is, if it is here
function public.place(ctx: any, g: any, panel: string?, there: Place?): Place?
    local pip = ctx.state.pipHere
    if not pip or pip.host ~= panel or (panel and not there) then
        return nil
    end
    local w, h = g.size.w, g.size.h
    local place = there
    if not place then
        local edge: behavior.Edge = pip.edge
        local upright = edge == "bottom" or edge == "top"
        -- Clear of the rounded corners
        local first, last = if upright then 56 else g.bar + 56, (if upright then w else h) - 56
        local spot = math.clamp(pip.at or pip.spot * (if upright then w else h), first, last)
        pip.along = spot
        local spotted: Place = {
            edge = edge, before = if upright then spot else spot - g.bar, after = (if upright then w else h) - spot,
            x = if upright then spot elseif edge == "left" then g.inner.x else g.inner.x + g.inner.w,
            y = if not upright then spot elseif edge == "top" then g.bar else g.inner.y + g.inner.h,
        }
        place = spotted
    end
    return place
end

-- A bit of glass at its foot, so that the edge of the frame curves pip to Pip
function public.foot(ctx: any, at: Place): any?
    local pip = ctx.state.pipHere
    if pip.leaving then
        return nil
    end
    local out, into, half = 9, 12, 31
    local upright = at.edge == "bottom" or at.edge == "top"
    local x = if upright then at.x - half elseif at.edge == "left" then at.x - into else at.x - out
    local y = if not upright then at.y - half elseif at.edge == "top" then at.y - into else at.y - out
    return ui.shape({
        key = "pip-" .. pip.id, align = "topLeading", dx = x, dy = y, w = if upright then 2 * half else out + into,
            h = if upright then out + into else 2 * half,
        radius = 4, reveal = { response = 0.3, bounce = 0.2, delay = if pip.host then 0.33 else 0 },
        morph = {
            anchor = behavior.towards(at.edge),
            stops = { if upright then { at = 0, h = 0.3 } else { at = 0, w = 0.3 }, { at = 1 } },
        },
    } :: any)
end

function public.draw(ctx: any, g: any, at: Place): any
    local pip = ctx.state.pipHere
    local w, h = g.size.w, g.size.h
    pip.topic = at.topic
    local now = behavior.mood(ctx, pip, at.mirror)

    -- The stage turns around its middle, which is this far from the foot.
    local away = body.sill - body.height / 2
    local outX = if at.edge == "left" then 1 elseif at.edge == "right" then -1 else 0
    local outY = if at.edge == "top" then 1 elseif at.edge == "bottom" then -1 else 0
    local figure: { [any]: any } = kit.at({ key = "pip", w = body.width, h = body.height, rotate = turns[at.edge], decorative = true },
        at.x + outX * away - body.width / 2, at.y + outY * away - body.height / 2)
    for index, part in body.draw(ctx, pip, now) do
        figure[index] = part
    end
    local tree: { [any]: any } = kit.at({ key = "pip-" .. pip.id, w = w, h = h, exit = at.exit }, 0, 0)
    tree[1] = ui.stack(figure :: any)

    local rain: any = pip.drift
    if rain then
        for index = 0, rain.count - 1 do
            local way = 45 + index * 17 % 30
            local aside = if rain.count == 1 then 26 else (index - (rain.count - 1) / 2) * 17
            local size = 13 + index * 5 % 8
            local dx, dy = outX * (64 + way) + (if outX == 0 then aside else 0), outY * (64 + way) + (if outY == 0 then aside - 10 else 0)
            tree[#tree + 1] = ui.stack(kit.at({
                key = `drop-{rain.id}-{index}`, w = 24, h = 24, decorative = true,
                appear = { opacity = 0, dx = -outX * way, dy = -outY * way + (if outY == 0 then 10 else 0),
                    animate = { duration = 1.3, curve = "easeOut" } },
                exit = { opacity = 0, dx = outX * 12, dy = outY * 12, animate = 0.45 },
                if rain.code == 0 then kit.label(ctx, "z", { size = size, weight = "bold", color = rain.tint }).node
                    else kit.icon(rain.code, { size = size, color = rain.tint } :: any).node,
            }, at.x + dx - 12, at.y + dy - 12))
        end
    end
    if pip.line then
        tree[#tree + 1] = bubble.draw(ctx, g, pip, at)
    end
    -- What takes the pointer stands still and upright.
    local wide, tall = if outX == 0 then 74 else 62, if outX == 0 then 62 else 74
    tree[#tree + 1] = ui.stack(kit.at({
        key = "touch", w = wide, h = tall, cursor = "pointer",
        onClick = touch.poke, onRightClick = touch.menu, onHover = touch.hover, onScroll = touch.stroke,
    }, at.x + outX * wide / 2 - wide / 2, at.y + outY * tall / 2 - tall / 2))
    return ui.stack(tree :: any)
end

return table.freeze(public)
