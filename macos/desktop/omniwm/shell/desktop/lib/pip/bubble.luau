--!strict
-- What Pip says, letter by letter, with buttons for what it offers. Like
-- life/PipBubble.qml.

local behavior = require("./behavior")
local kit = require("../kit")
local theme = require("../theme")

local bubble = {}

-- Lines of text. All of it is laid out from the start, so that no word jumps to
-- the next line while Pip is talking.
local function wrap(ctx: any, text: string): ({ string }, number, number)
    local style = { font = theme.font, size = theme.fontSize, weight = "medium" }
    local rows, widest, height = {}, 0, 17
    for paragraph in string.gmatch(text .. "\n", "([^\n]*)\n") do
        local row = ""
        for word in string.gmatch(paragraph, "%S+") do
            local longer = if row == "" then word else row .. " " .. word
            if row ~= "" and ctx.format.measure(longer, style) > 230 then
                rows[#rows + 1] = row
                row = word
            else
                row = longer
            end
        end
        rows[#rows + 1] = row
    end
    for _, row in rows do
        local w, h = ctx.format.measure(row, style)
        widest, height = math.max(widest, math.ceil(w)), math.max(height, math.ceil(h))
    end
    return rows, widest, height :: number
end

function bubble.draw(ctx: any, g: any, pip: any, place: behavior.Place): any
    local rows, width, height = wrap(ctx, pip.line)
    -- Buttons for what it offers
    local buttons: kit.Part? = nil
    if pip.offers then
        local parts = {}
        for index, offer in pip.offers do
            local label = kit.label(ctx, offer[1], { size = 12, h = 26, color = if index == 1 then theme.accentText else theme.text })
            parts[index] = kit.canvas({
                key = "offer-" .. index, w = label.w + 20, h = 26, radius = theme.radiusSmall, cursor = "pointer",
                fill = if index == 1 then theme.accent else theme.raised,
                    hover = if index == 1 then theme.lighter(theme.accent, 1.15) else theme.hover,
                hoverAnimate = theme.quick, pressScale = 0.92, pressAnimate = theme.bounce,
                onClick = function(next)
                    local now = next.state.pipHere
                    if now and now.id == pip.id and not now.leaving then
                        now.line, now.offers, now.reading = nil, nil, false
                        offer[2](next)
                    end
                end,
            }, { { label, 10, 0 } })
        end
        buttons = kit.row(6, parts, 26)
    end
    local textHeight = #rows * height
    local w = math.max(width, if buttons then buttons.w else 0) + 2 * theme.padding
    local h = textHeight + 20 + (if buttons then 36 else 0)
    local edge = place.edge
    local upright = edge == "bottom" or edge == "top"
    local size = if upright then w else h
    local along = math.max(12 - place.before, math.min(place.after - size - 12, -size / 2))
    local x, y = place.x + along, place.y + along
    if edge == "bottom" then y = place.y - 78 - h elseif edge == "top" then y = place.y + 78
        elseif edge == "left" then x = place.x + 78 else x = place.x - 78 - w end
    local tipX, tipY = -along - 6.5, -along - 6.5
    if edge == "bottom" then tipY = h - 8 elseif edge == "top" then tipY = -5 elseif edge == "left" then tipX = -5 else tipX = w - 8 end
    if edge == "top" and y + h > g.size.h - 12 then
        -- No room below a big panel
        x, y, tipX, tipY = place.x + 48, place.y + 12, -5, 12
    elseif edge == "bottom" and y < g.bar + 12 then
        -- Nor above one
        x, y, tipX, tipY = place.x - 48 - w, place.y - 12 - h, w - 8, h - 25
    end
    local inside = math.clamp(y, g.bar + 8, g.size.h - 12 - h)
    tipY += y - inside
    y = inside
    local fill = "#1c1f2c"
    local texts: { [any]: any } = kit.at({ w = w, h = h, radius = theme.radius, fill = fill, border = theme.outline, borderWidth = 1 },
        0, 0)
    local left = pip.letters
    for index, row in rows do
        local length = utf8.len(row) or #row
        local shown = if left >= length then row elseif left <= 0 then "" else string.sub(row, 1, (utf8.offset(row, left + 1) or 1) - 1)
        left -= length + 1
        texts[index] = ui.text(kit.at({ key = "row" .. index, text = shown, font = theme.font, size = theme.fontSize, weight = "medium",
            color = theme.text }, theme.padding, 10 + (index - 1) * height))
    end
    if buttons then
        texts[#texts + 1] = ui.stack(kit.at({ key = "offers", w = buttons.w, h = 26, buttons.node }, theme.padding, textHeight + 20))
    end
    local anchor = behavior.towards(edge)
    return ui.stack(kit.at({
        key = "bubble-" .. pip.said, w = w, h = h,
        -- Doesn't leave while somebody is reading.
        onHover = function(next, event)
            if next.state.pipHere then
                next.state.pipHere.reading = event.phase == "began"
            end
        end,
        appear = { opacity = 0, scale = 0.6, anchor = anchor, animate = theme.bounce },
        exit = { opacity = 0, scale = 0.8, anchor = anchor, animate = theme.leave },
        -- The tip pointing at Pip
        ui.box(kit.at({ w = 13, h = 13, radius = 2, rotate = 45, fill = fill }, tipX, tipY)),
        ui.stack(texts :: any),
    }, x, y))
end

return table.freeze(bubble)
