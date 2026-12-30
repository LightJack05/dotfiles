--!strict
-- The border around the screen, the bar and everything that grows out of them:
-- one body of glass, like frame/FrameShape.qml. OmniWM melts shapes of a body
-- into each other, which rounds the corners where they meet.

local kit = require("./kit")
local theme = require("./theme")

type Rect = { x: number, y: number, w: number, h: number }

-- A box that grows out of an edge of the frame. The rect is what shows of it.
export type Surface = {
    key: string,
    edge: "top" | "bottom" | "left" | "right",
    rect: Rect,
    part: kit.Part,
    -- Tells apart what is shown on a surface that turns into something else
    content: string?,
    spring: any?,
    onHover: ((any, any) -> ())?,
    onOutside: ((any) -> ())?,
}

export type Geometry = {
    size: { w: number, h: number },
    bar: number,
    inner: Rect,
    notch: { x: number, w: number, h: number }?,
    display: string,
}

local frame = {}

function frame.geometry(ctx: any): Geometry
    local island = ctx.data.island
    local notch = island.notch
    -- Next to a notch, macOS keeps windows out of the whole strip, also without a
    -- menu bar. The bar fills it. Has to match island.room in shell.luau.
    local bar = math.max(theme.barHeight, island.menuBar, if notch then notch.h else 0)
    local w, h = island.size.w, island.size.h
    return {
        size = { w = w, h = h },
        bar = bar,
        inner = { x = theme.border, y = bar, w = w - 2 * theme.border, h = h - bar - theme.border },
        notch = notch,
        display = ctx.data.bar.monitorId,
    }
end

-- Where a box of this width hangs from the bar. Close to the end of the screen
-- it attaches to the border.
function frame.hang(g: Geometry, center: number, width: number): number
    local left, right = g.inner.x, g.inner.x + g.inner.w
    local x = center - width / 2
    if x < left + 2 * theme.radius then
        return left
    elseif x + width > right - 2 * theme.radius then
        return right - width
    end
    return x
end

-- The shape reaches into the frame, which hides its corners on that side.
local function shape(g: Geometry, s: Surface)
    local r = s.rect
    local reach = theme.radius
    local left, right = g.inner.x, g.inner.x + g.inner.w
    local x0, x1, y0, y1 = r.x, r.x + r.w, r.y, r.y + r.h
    if s.edge == "top" or y0 <= g.inner.y then y0 -= reach end
    if s.edge == "bottom" or y1 >= g.inner.y + g.inner.h then y1 += reach end
    if s.edge == "left" or x0 <= left then x0 -= reach end
    if s.edge == "right" or x1 >= right then x1 += reach end
    local box = { x = x0, y = y0, w = x1 - x0, h = y1 - y0 }
    local spring = s.spring or theme.bounce
    local sideways = s.edge == "left" or s.edge == "right"
    local first: any, over: any
    if sideways then
        first, over = { at = 0, w = reach / box.w }, { at = 1.2, w = 1.2 - 0.2 * reach / box.w }
    else
        first, over = { at = 0, h = reach / box.h }, { at = 1.2, h = 1.2 - 0.2 * reach / box.h }
    end
    return ui.shape({
        key = "shape-" .. s.key, align = "topLeading", dx = box.x, dy = box.y, w = box.w, h = box.h,
        radius = theme.radius, animate = theme.morph,
        reveal = { response = spring.response, bounce = spring.bounce },
        morph = {
            anchor = {
                x = if s.edge == "left" then 0 elseif s.edge == "right" then 1 else 0.5,
                y = if s.edge == "top" then 0 elseif s.edge == "bottom" then 1 else 0.5,
            },
            stops = { first, { at = 1 }, over },
        },
    } :: any)
end

-- Blurring what is behind costs power: macOS does it for the size of the whole
-- body, which is the screen, whenever something below moves. The border and the
-- bar only have the wallpaper behind them, so the body blurs while something is
-- open, and a bit longer for what is closing. Otherwise only the bar does.
function frame.blurs(ctx: any, open: boolean): boolean
    local state = ctx.state
    if open then
        state.blur = "open"
    elseif state.blur == "open" then
        state.blur = "closing"
        omniwm.after(0.5, function()
            if state.blur == "closing" then
                state.blur = nil
            end
        end)
    end
    return state.blur ~= nil
end

function frame.barBlur(g: Geometry)
    return ui.box(kit.at({ key = "bar-blur", w = g.size.w, h = g.bar, material = "regular", fill = 0, blurRadius = theme.blur,
        saturation = theme.saturation,
        decorative = true }, 0, 0))
end

-- Extra is one more shape to melt into it.
function frame.glass(g: Geometry, surfaces: { Surface }, blurs: boolean, extra: any?)
    local inner = g.inner
    -- OmniWM draws rounded inner corners only when the outside of the frame is
    -- well beyond the screen.
    local thick = 2 * theme.blend + g.bar + 2 * theme.radius
    local body: { [any]: any } = kit.at({
        key = "frame", w = g.size.w, h = g.size.h, fill = theme.frame,
        backdrop = blurs, blurRadius = if blurs then theme.blur else nil, saturation = if blurs then theme.saturation else nil,
        blend = theme.blend, rim = 0.12, shadow = 0,
        ui.shape({
            key = "border", shape = "frame", align = "topLeading", dx = inner.x - thick, dy = inner.y - thick,
            w = inner.w + 2 * thick, h = inner.h + 2 * thick, radius = theme.radius + thick, thickness = thick,
        }),
    }, 0, 0)
    for _, surface in surfaces do
        body[#body + 1] = shape(g, surface)
    end
    body[#body + 1] = extra
    return ui.glass(body :: any)
end

local function nothing() end

function frame.content(s: Surface)
    local r = s.rect
    local from = {
        opacity = 0,
        dx = if s.edge == "left" then -30 elseif s.edge == "right" then 30 else 0,
        dy = if s.edge == "top" then -24 elseif s.edge == "bottom" then 24 else 0,
    }
    local appear: any, exit: any = table.clone(from), table.clone(from)
    -- Not before there is glass behind it
    appear.delay = 0.07
    appear.animate = s.spring or theme.bounce
    exit.animate = theme.leave
    local props: { [any]: any } = kit.at({
        key = "surface-" .. s.key, w = r.w, h = r.h, animate = theme.morph, appear = appear, exit = exit,
        -- Clicks on it don't reach the window below.
        onClick = nothing,
        ui.stack({
            key = s.content or s.key, w = s.part.w, h = s.part.h,
            appear = { opacity = 0, animate = theme.quick }, exit = { opacity = 0, animate = 0.08 },
            s.part.node,
        }),
    }, r.x, r.y)
    if s.onHover then
        props.onHover = s.onHover
    end
    local outside = s.onOutside
    if outside then
        props.onOutsidePress = function(ctx, event)
            -- Something else of the shell deals with it.
            if not event.claimed then
                outside(ctx)
            end
        end
    end
    return ui.stack(props :: any)
end

return table.freeze(frame)
