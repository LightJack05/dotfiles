--!strict
-- All special workspaces. A click opens one or, if it is in front, closes it.
local kit = require("../kit")
local popouts = require("../popout-state")
local specials = require("../specials")

local width = 250

return function(ctx: any): kit.Part
    local parts = { kit.header(ctx, width, "Special workspaces") }
    for _, special in specials.list do
        local pad = specials.pad(ctx, special.slot)
        local count, title = 0, ""
        for _, item in if pad then pad.windows else {} do
            count += #item.windows
            title = if item.windows[1] and item.windows[1].title ~= "" then item.windows[1].title else item.name
        end
        parts[#parts + 1] = kit.entry(ctx, width, {
            key = "special-" .. special.name, icon = special.icon, title = special.title,
            subtitle = if count == 0 then `Empty  ·  SUPER + ALT + {special.key} starts it` elseif count == 1 then title else `{count} windows`,
            active = pad ~= nil and pad.visible,
            onClick = if count == 0 then nil else function(next)
                popouts.close(next)
                specials.toggle(special.slot)
            end,
        })
    end
    return kit.column(width, 6, parts)
end
