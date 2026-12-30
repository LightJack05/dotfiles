--!strict
-- Slides in from the right: quick settings above the notifications, like
-- notifications/Panel.qml. macOS keeps showing its own banners.

local kit = require("../kit")
local quick = require("../quick")
local theme = require("../theme")

local boxWidth = 390
local shownCards = 20

local function age(ctx: any, date: number): string
    local now = ctx.data.seconds
    local minutes = math.floor((now - date) / 60)
    if minutes < 1 then
        return "now"
    elseif minutes < 60 then
        return `{minutes} min`
    end
    local there: number = date + (ctx.format.offset(date) or 0)
    return (if minutes < 720 then os.date("!%H:%M", there) else os.date("!%a %H:%M", there)) :: string
end

local function card(ctx: any, width: number, item: any, names: { [string]: string }): kit.Part
    local room = width - 72
    local parts = { kit.canvas({ w = room, h = 16 }, {
        { kit.label(ctx, names[item.bundle] or item.bundle, { w = room - 100, h = 16, size = 11, color = theme.textDim }), 0, 0 },
        { kit.label(ctx, if item.date then age(ctx, item.date) else "", { w = 70, h = 16, size = 11, align = "trailing",
            color = theme.textDim }), room - 96, 0 },
        { kit.iconButton({ code = 0xf0156, size = 22, icon = 13, help = "Dismiss",
            onClick = `notifications dismiss {item.bundle} {item.id}` }), room - 20, -3 },
    }) }
    if item.title ~= "" then
        parts[#parts + 1] = kit.label(ctx, item.title, { w = room, lines = 2 })
    end
    local body = if item.subtitle ~= "" and item.body ~= "" then `{item.subtitle}\n{item.body}` else item.subtitle .. item.body
    if body ~= "" then
        parts[#parts + 1] = kit.label(ctx, body, { w = room, lines = 6, weight = "regular", color = theme.textDim })
    end
    local texts = kit.column(room, 3, parts)
    local height = math.max(60, texts.h + 24)
    return kit.canvas({
        key = "card-" .. item.id, w = width, h = height, radius = theme.radiusSmall, fill = theme.raised, hover = theme.hover,
        hoverAnimate = theme.quick, animate = theme.bounce, cursor = "pointer",
        appear = { opacity = 0, dx = 60, animate = theme.bounce }, exit = { opacity = 0, dx = 120, animate = theme.leave },
        onClick = "notifications open " .. item.bundle,
    }, {
        { { node = ui.icon({ app = item.bundle, placeholder = "bell", w = 36, h = 36 }), w = 36, h = 36 }, 12, 12 },
        { texts, 60, 12 },
    })
end

return function(ctx: any, g: any): any
    local width = boxWidth - 2 * theme.padding
    local height = g.inner.h
    local feed = ctx.data.notifications
    local items = if feed then feed.items else {}
    local tiles = quick.tiles(ctx, width, { playful = true })
    local top = theme.padding + tiles.h + 16
    local header = kit.header(ctx, width, "Notifications", if #items > 0 then {
        kit.iconButton({ code = 0xf05e9, help = "Dismiss all", onClick = "notifications dismiss-all" }),
    } else nil)
    local listTop = top + header.h + 8
    local listHeight = height - listTop - (if ctx.state.pip then 72 else theme.padding)

    local list: kit.Part
    if feed and feed.state == "accessDenied" then
        list = kit.entry(ctx, width, {
            key = "access", icon = 0xf033e, iconColor = theme.yellow, title = "Show the notifications",
            subtitle = "OmniWM needs Full Disk Access", onClick = "notifications settings",
        })
    elseif #items == 0 then
        local bell = kit.icon(0xf009c, { size = 34, color = theme.textDim, w = width, h = 44 })
        list = kit.canvas({ w = width, h = listHeight }, { { kit.column(width, 8, {
            bell, kit.label(ctx, "Nothing new", { w = width, align = "center", color = theme.textDim }),
        }), 0, listHeight / 2 - 40 } })
    else
        local names = {}
        for _, app in feed.apps do
            names[app.bundle] = app.name or app.bundle
        end
        local cards = {}
        for index, item in items do
            if index > shownCards then
                break
            end
            cards[index] = card(ctx, width, item, names)
        end
        local all = kit.column(width, 8, cards)
        list = {
            node = ui.column({ key = "notifications", w = width, h = listHeight, scroll = true, center = false, all.node }),
            w = width, h = listHeight,
        }
    end
    return {
        key = "notifications", edge = "right", spring = theme.softBounce,
        pip = { edge = "bottom", x = g.inner.x + g.inner.w - boxWidth / 2, y = g.inner.y + height, before = 200, after = 199,
            topic = "mail",
            exit = { opacity = 0, dx = boxWidth, animate = theme.leave } },
        rect = { x = g.inner.x + g.inner.w - boxWidth, y = g.inner.y, w = boxWidth, h = height },
        part = kit.canvas({ w = boxWidth, h = height }, {
            { tiles, theme.padding, theme.padding }, { header, theme.padding, top }, { list, theme.padding, listTop },
        }),
    }
end
