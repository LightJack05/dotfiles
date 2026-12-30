--!strict
local kit = require("../kit")
local theme = require("../theme")

local cell, day = 32, 86400

-- Days since 1970 of a date
local function days(year: number, month: number, date: number): number
    return math.floor(os.time({ year = year, month = month, day = date, hour = 12 } :: any) / day)
end

-- 0 is Monday.
local function weekday(number: number): number
    return (number + 3) % 7
end

local function isoWeek(number: number): number
    local thursday = number + 3 - weekday(number)
    local year = tonumber(os.date("!%Y", thursday * day)) :: number
    return 1 + math.floor((thursday - days(year, 1, 1)) / 7)
end

return function(ctx: any): kit.Part
    local width = 8 * cell
    local now = kit.now(ctx)
    local today = math.floor(now / day)
    local offset = ctx.state.calendarOffset or 0
    local year, month = tonumber(os.date("!%Y", now)) :: number, tonumber(os.date("!%m", now)) :: number
    local index = year * 12 + month - 1 + offset
    year, month = math.floor(index / 12), index % 12 + 1
    local first = days(year, month, 1)
    local start = first - weekday(first)

    local function turn(by: number)
        return function(next: any)
            next.state.calendarOffset = (next.state.calendarOffset or 0) + by
        end
    end
    local items = {
        { { node = ui.stack({
            key = "today", w = 180, h = 28, cursor = "pointer", help = "Today",
            onClick = function(next) next.state.calendarOffset = 0 end,
            kit.label(ctx, os.date("!%B %Y", first * day) :: string, { size = 15, h = 28, w = 180 }).node,
        }), w = 180, h = 28 }, 8, 0 },
        { kit.iconButton({ code = 0xf0141, onClick = turn(-1) }), width - 56, 0 },
        { kit.iconButton({ code = 0xf0142, onClick = turn(1) }), width - 28, 0 },
    }
    for column, name in { "Mo", "Tu", "We", "Th", "Fr", "Sa", "Su" } do
        items[#items + 1] = { kit.label(ctx, name, { w = cell, h = 24, size = 11, align = "center", color = theme.textDim }),
            column * cell, 36 }
    end
    -- Six weeks, each led by its week number
    for week = 0, 5 do
        local y = 60 + week * 28
        items[#items + 1] = { kit.label(ctx, tostring(isoWeek(start + week * 7)), {
            w = cell, h = 28, size = 10, align = "center", color = theme.textDim, opacity = 0.6,
        }), 0, y }
        for column = 1, 7 do
            local number = start + week * 7 + column - 1
            local isToday = number == today
            local inside = tonumber(os.date("!%m", number * day)) == month
            if isToday then
                items[#items + 1] = { { node = ui.box({ w = cell, h = 28, radius = theme.radiusSmall, fill = theme.accent }), w = cell,
                    h = 28 }, column * cell, y }
            end
            items[#items + 1] = { kit.label(ctx, tostring(tonumber(os.date("!%d", number * day))), {
                w = cell, h = 28, align = "center", opacity = if inside then 1 else 0.35,
                color = if isToday then theme.accentText elseif column > 5 then theme.pink else theme.text,
            }), column * cell, y }
        end
    end
    return kit.canvas({ w = width, h = 60 + 6 * 28 }, items)
end
