--!strict
-- The building blocks of the shell, like components/ of the Linux shell.
--
-- Everything is a part: an element and its size. Sizes have to be known up
-- front, because the frame grows around what it shows.

local theme = require("./theme")

export type Part = { node: any, w: number, h: number }
type Handler = (any, any) -> ()
type Action = string | Handler

local kit = {}

-- Puts an element at a place in its stack, measured from the top left.
function kit.at(props: { [any]: any }, x: number, y: number)
    props.align = "topLeading"
    props.dx = x
    props.dy = y
    return props
end

-- A stack of parts at fixed places: { part, x, y }
function kit.canvas(props: { [any]: any }, items: { { any } }): Part
    for _, item in items do
        local part, x, y = item[1], item[2], item[3]
        props[#props + 1] = ui.stack(kit.at({ w = part.w, h = part.h, part.node }, x or 0, y or 0))
    end
    return { node = ui.stack(props :: any), w = props.w, h = props.h }
end

function kit.column(width: number, gap: number, parts: { Part }): Part
    local props: { [any]: any } = { gap = gap, w = width, center = false }
    local height = 0
    for index, part in parts do
        props[index] = part.node
        height += part.h + (if index > 1 then gap else 0)
    end
    props.h = height
    return { node = ui.column(props :: any), w = width, h = height }
end

-- Parts next to each other, all in the middle of the height
function kit.row(gap: number, parts: { Part }, height: number?): Part
    local props: { [any]: any } = { gap = gap }
    local width, tallest = 0, height or 0
    for index, part in parts do
        props[index] = part.node
        width += part.w + (if index > 1 then gap else 0)
        tallest = math.max(tallest, part.h)
    end
    props.w, props.h = width, tallest
    return { node = ui.row(props :: any), w = width, h = tallest }
end

function kit.space(width: number, height: number): Part
    return { node = ui.box({ w = width, h = height }), w = width, h = height }
end

export type LabelStyle = {
    w: number?, h: number?, size: number?, color: string?, weight: any?, align: any?, lines: number?,
    opacity: number?, key: string?,
}

-- Text in the middle of its height. With a width it is cut off there.
function kit.label(ctx: any, text: string, style: any?): Part
    local s: LabelStyle = style or {}
    local size = s.size or theme.fontSize
    local weight = s.weight or "semibold"
    local lines = s.lines or 1
    local width, height = ctx.format.measure(text, {
        font = theme.font, size = size, weight = weight, lines = lines,
        maxWidth = if lines > 1 then s.w else nil,
    })
    local w, h = s.w or math.ceil(width), s.h or math.ceil(height)
    return {
        node = ui.stack({
            key = s.key, w = w, h = h,
            ui.text({
                text = text, font = theme.font, size = size, weight = weight, lines = lines,
                color = s.color or theme.text, opacity = s.opacity,
                maxWidth = s.w, align = s.align or "leading", animate = theme.quick,
            }),
        }),
        w = w, h = h,
    }
end

-- A codepoint of the Nerd Font, in the middle of its box
function kit.icon(code: number, style: { size: number?, color: string?, w: number?, h: number?, key: string?, pulse: any? }?): Part
    local s: any = style or {}
    local size = s.size or 16
    local w, h = s.w or math.ceil(size * 1.15), s.h or math.ceil(size * 1.25)
    return {
        node = ui.stack({
            key = s.key, w = w, h = h, pulse = s.pulse,
            ui.text({ text = utf8.char(code), font = theme.iconFont, size = size, color = s.color or theme.text, animate = theme.quick }),
        }),
        w = w, h = h,
    }
end

export type IconButton = {
    code: number, onClick: Action?, size: number?, icon: number?, fill: string?, color: string?, help: string?,
    enabled: boolean?, round: boolean?, key: string?,
}

function kit.iconButton(p: IconButton): Part
    local size = p.size or 28
    local enabled = p.enabled ~= false
    return {
        node = ui.stack({
            key = p.key or ("button-" .. p.code), w = size, h = size, radius = if p.round then size / 2 else theme.radiusSmall,
            fill = p.fill or 0, hover = if not enabled then nil elseif p.fill then theme.alpha(p.fill, 0.85) else theme.hover,
            opacity = if enabled then 1 else 0.35, animate = theme.quick, hoverAnimate = theme.quick,
            help = p.help, cursor = if enabled then "pointer" else nil,
            pressScale = if enabled then 0.9 else nil, pressAnimate = theme.bounce,
            onClick = if enabled then p.onClick else nil,
            kit.icon(p.code, { color = p.color, size = p.icon }).node,
        }),
        w = size, h = size,
    }
end

-- A title with controls on the right
function kit.header(ctx: any, width: number, text: string, controls: { Part }?): Part
    local right = kit.row(8, controls or {}, 28)
    return kit.canvas({ w = width, h = 28 }, {
        { kit.label(ctx, text, { size = 15, h = 28, w = width - right.w - 12 }), 4, 0 },
        { right, width - right.w, 0 },
    })
end

function kit.section(ctx: any, width: number, text: string): Part
    return kit.canvas({ w = width, h = 20 }, {
        { kit.label(ctx, text, { size = 11, color = theme.textDim, w = width - 4, h = 14 }), 4, 6 },
    })
end

export type Entry = {
    key: string, icon: number?, image: any?, title: string, subtitle: string?, badge: number?, active: boolean?,
    iconColor: string?, fill: string?, onClick: Action?, h: number?, target: string?, preview: boolean?,
}

-- A list row with an icon, a title and an optional second line
function kit.entry(ctx: any, width: number, p: Entry): Part
    local height = p.h or 38
    local color = if p.active then theme.accentText else theme.text
    local dim = if p.active then theme.accentText else theme.textDim
    local room = width - 39 - (if p.badge then 34 else 12)
    local texts = { kit.label(ctx, p.title, { w = room, color = color }) }
    if p.subtitle and p.subtitle ~= "" then
        texts[2] = kit.label(ctx, p.subtitle, { w = room, size = 11, color = dim })
    end
    local lines = kit.column(room, 0, texts)
    local items = {
        { if p.image then { node = p.image, w = 18, h = 18 }
            else kit.icon(p.icon or 0xf0328, { w = 18, h = 20, color = if p.active then theme.accentText else p.iconColor }),
            11, (height - (if p.image then 18 else 20)) / 2 },
        { lines, 39, (height - lines.h) / 2 },
    }
    if p.badge then
        items[3] = { kit.icon(p.badge, { size = 13, w = 16, h = 18, color = dim }), width - 28, (height - 18) / 2 }
    end
    return kit.canvas({
        key = p.key, w = width, h = height, radius = theme.radiusSmall,
        fill = if p.active then p.fill or theme.accent else theme.raised,
        hover = if p.active or not p.onClick then nil else theme.hover,
        animate = theme.quick, hoverAnimate = theme.quick, cursor = if p.onClick then "pointer" else nil,
        onClick = p.onClick, target = p.target, preview = p.preview,
    }, items)
end

export type Slider = {
    key: string, value: number, icon: number, fill: string?, onChange: ((any, number) -> ())?,
}

-- A thick slider from 0 to 1 with an icon inside. The one OmniWM brings is a
-- thin line, so this one follows the pointer itself.
function kit.slider(width: number, p: Slider): Part
    local height = 28
    local change = p.onChange
    local function follow(ctx: any, event: any)
        if change and event.x and event.phase ~= "up" and event.phase ~= "cancel" and event.phase ~= "cancelled" then
            change(ctx, math.clamp((event.x - height / 2) / (width - height), 0, 1))
        end
    end
    local props: { [any]: any } = {
        key = p.key, w = width, h = height, radius = theme.radiusSmall, fill = theme.raised,
        -- Never narrower than the icon
        ui.box({
            key = "level", align = "leading", w = height + (width - height) * math.clamp(p.value, 0, 1), h = height,
            radius = theme.radiusSmall, fill = p.fill or theme.accent, animate = theme.quick,
        }),
        ui.stack({ align = "leading", w = height, h = height, kit.icon(p.icon, { color = theme.accentText }).node }),
    }
    if change then
        props.cursor = "pointer"
        props.onPress = follow
        props.gesture = { axis = "x", source = "pointer", threshold = 1 }
        props.gestureEvents = "all"
        props.onGesture = follow
        props.onScroll = function(ctx: any, event: any)
            change(ctx, math.clamp(p.value + kit.steps(event) * 0.05, 0, 1))
        end
    end
    return { node = ui.stack(props :: any), w = width, h = height }
end

-- Scrolling in notches of a mouse wheel. Trackpads send fractions of one.
function kit.steps(event: any): number
    return if event.precise then event.dy / 40 else math.sign(event.dy)
end

-- The slider with its percentage next to it
function kit.level(ctx: any, width: number, p: Slider): Part
    return kit.canvas({ w = width, h = 28 }, {
        { kit.slider(width - 46, p), 0, 0 },
        { kit.label(ctx, `{math.round(p.value * 100)}%`, { w = 40, h = 28, align = "trailing" }), width - 40, 0 },
    })
end

function kit.toggle(key: string, checked: boolean, onClick: Action?): Part
    return {
        node = ui.stack({
            key = key, w = 40, h = 22, radius = 11, fill = if checked then theme.accent else theme.hover,
            animate = theme.quick, cursor = "pointer", onClick = onClick,
            ui.box({
                key = "knob", align = "topLeading", dx = if checked then 21 else 3, dy = 3, w = 16, h = 16, radius = 8,
                fill = if checked then theme.accentText else theme.text,
                -- Stretches on its way like a drop.
                animate = theme.bounce, trail = true,
            }),
        }),
        w = 40, h = 22,
    }
end

-- A name and a value above a bar
function kit.gauge(ctx: any, width: number, p: { key: string, name: string, value: string, level: number, tint: string }): Part
    local value = kit.label(ctx, p.value, { size = 11, color = theme.textDim, h = 15 })
    return kit.canvas({ key = p.key, w = width, h = 26 }, {
        { kit.label(ctx, p.name, { size = 12, h = 15, w = math.max(0, width - value.w - 10) }), 0, 0 },
        { value, width - value.w, 0 },
        { { node = ui.stack({
            w = width, h = 6, radius = 3, fill = theme.hover,
            ui.box({ key = "level", align = "leading", w = math.max(6, width * math.clamp(p.level, 0, 1)), h = 6, radius = 3,
                fill = p.tint, animate = theme.softBounce }),
        }), w = width, h = 6 }, 0, 20 },
    })
end

-- Values from 0 to the peak as a filled curve, the latest on the right
function kit.graph(width: number, height: number, values: { number }, peak: number, tint: string, slots: number): Part
    local shown = math.min(#values, slots)
    if shown < 2 then
        return kit.space(width, height)
    end
    local step = width / (slots - 1)
    local points = {}
    for index = 1, shown do
        local value = math.clamp(values[#values - shown + index] / math.max(peak, 1e-9), 0, 1)
        points[index] = string.format("%.1f %.1f", width - (shown - index) * step, height - 2 - value * (height - 4))
    end
    local line = "M " .. table.concat(points, " L ")
    local left = width - (shown - 1) * step
    return {
        node = ui.stack({
            w = width, h = height,
            ui.path({ w = width, h = height, fill = theme.alpha(tint, 0.18),
                d = `{line} L {width} {height} L {string.format("%.1f", left)} {height} Z` }),
            ui.path({ w = width, h = height, border = tint, borderWidth = 2, fill = 0, d = line }),
        }),
        w = width, h = height,
    }
end

-- Samples for a pulse: a little hop that lands with two small bounces
function kit.hop(key: string, height: number): any
    local samples = {}
    for index = 0, 31 do
        local t = index / 31
        local up = if t < 0.25 then math.sin(t / 0.25 * math.pi / 2)
            elseif t < 0.6 then 1 - ((t - 0.25) / 0.35) ^ 2
            elseif t < 0.85 then 0.25 * math.sin((t - 0.6) / 0.25 * math.pi)
            else 0.06 * math.sin((t - 0.85) / 0.15 * math.pi)
        samples[index + 1] = -height * up
    end
    samples[32] = 0
    return { key = key, duration = 0.4, dy = samples }
end

-- What to measure time by: minutes and seconds of a track
function kit.time(seconds: number): string
    local whole = math.max(0, math.floor(seconds))
    return string.format("%d:%02d", math.floor(whole / 60), whole % 60)
end

function kit.duration(minutes: number): string
    local hours = math.floor(minutes / 60)
    return if hours > 0 then `{hours} h {math.floor(minutes % 60)} min` else `{math.floor(minutes)} min`
end

-- The local time in seconds, so that os.date("!…") shows it
function kit.now(ctx: any): number
    local seconds = ctx.data.seconds
    return seconds + (ctx.format.offset(seconds) or 0)
end

return table.freeze(kit)
