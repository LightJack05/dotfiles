--!strict
-- Knocking calls Pip: the pointer bumps into the edge of the screen twice at the
-- same place, or double-clicks the border. Like frame/Knock.qml.

local behavior = require("./behavior")
local kit = require("../kit")
local theme = require("../theme")

local knock = {}

-- Somebody knocked on an edge of the screen.
function knock.answer(ctx: any, edge: string, at: number)
    local state = ctx.state
    local pip = state.pipHere
    if not state.pip or state.game or (pip and pip.host) then
        return
    end
    if pip and not pip.leaving and pip.edge == edge and math.abs((pip.along or 0) - at) < 100 then
        behavior.squeeze(ctx, pip)
        behavior.feel(ctx, pip, "happy", 1.6)
        behavior.say(ctx, pip, behavior.pick("here"))
        return
    end
    local function answer()
        behavior.visit(ctx, edge, at, function(now)
            behavior.feel(ctx, now, "happy", 1.8)
            behavior.say(ctx, now, behavior.pick("answers"))
        end)
    end
    if not pip then
        answer()
    elseif pip.leaving then
        pip.run = answer
    else
        behavior.hide(ctx, pip, answer)
    end
end

-- The pointer bumped into an edge. Twice at the same place is a knock.
local function bump(ctx: any, edge: string, at: number)
    local state = ctx.state
    local last = state.bump
    if last and last.edge == edge and math.abs(last.at - at) < 120 then
        state.bump = nil
        knock.answer(ctx, edge, at)
        return
    end
    local id = (state.bumps or 0) + 1
    state.bumps, state.bump = id, { edge = edge, at = at, id = id }
    omniwm.after(0.8, function()
        if state.bump and state.bump.id == id then
            state.bump = nil
        end
    end)
end

-- The borders, which hear bumps and double clicks. The one below the bar is left
-- out, as macOS shows its menu bar there.
function knock.doors(ctx: any, g: any): { any }
    if not ctx.state.pip then
        return {}
    end
    local w, h, thick = g.size.w, g.size.h, theme.border
    local list = {}
    for index, door in {
        { "left", 0, g.bar, thick, h - g.bar }, { "right", w - thick, g.bar, thick, h - g.bar }, { "bottom", 0, h - thick, w, thick },
    } :: { { any } } do
        local edge, x, y = door[1], door[2], door[3]
        local function place(event: any): number
            return if edge == "bottom" then x + (event.x or 0) else y + (event.y or 0)
        end
        list[index] = ui.box(kit.at({
            key = "door-" .. edge, w = door[4], h = door[5],
            onHover = function(next, event)
                if event.phase == "began" then
                    bump(next, edge, place(event))
                end
            end,
            onClick = function(next, event)
                if event.clicks == 2 then
                    knock.answer(next, edge, place(event))
                end
            end,
        }, x, y))
    end
    return list
end

return table.freeze(knock)
