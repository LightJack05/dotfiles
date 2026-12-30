--!strict
-- Hide and seek: Pip shows up somewhere for a moment, five times. The score is in
-- ctx.state.game while a game is on.

local behavior = require("./behavior")
local theme = require("../theme")

local game = {}

local rounds = 5

local function seek(ctx: any)
    local state = ctx.state.game
    if not state then
        behavior.wait(ctx)
        return
    end
    state.round += 1
    if state.round <= rounds then
        behavior.visit(ctx, nil, nil, function(now)
            -- Too slow
            behavior.after(ctx, now, "slow", 1.5, function(late) behavior.hide(ctx, late, function() seek(ctx) end) end)
        end)
        return
    end
    local score = state.caught
    ctx.state.game = nil
    behavior.visit(ctx, nil, nil, function(now)
        behavior.feel(ctx, now, if score == rounds then "love" else "happy", 3.5)
        if score == rounds then
            behavior.drift(ctx, now, 0xf02d1, theme.pink, 7)
        else
            behavior.drift(ctx, now, 0xf1056, theme.yellow, 7)
        end
        behavior.say(ctx, now, if score == rounds then `{score} of {rounds}! You're faster than my event loop.`
            elseif score > 2 then `{score} of {rounds}. All tests passed. Well, most.`
            else `{score} of {rounds}. I'd blame the latency.`)
    end)
end

function game.play(ctx: any, pip: any)
    ctx.state.game = { round = 0, caught = 0 }
    pip.busy = true
    -- Forget about leaving.
    pip.timers.stay = (pip.timers.stay or 0) + 1
    behavior.feel(ctx, pip, "happy", 2.5)
    behavior.say(ctx, pip, `Hide and seek! Catch me {rounds} times. Ready?`)
    behavior.after(ctx, pip, "begin", 2.6, function(now) behavior.hide(ctx, now, function() seek(ctx) end) end)
end

function game.tagged(ctx: any, pip: any)
    if pip.busy then
        return
    end
    pip.busy = true
    pip.timers.slow = (pip.timers.slow or 0) + 1
    ctx.state.game.caught += 1
    behavior.squeeze(ctx, pip)
    behavior.feel(ctx, pip, "happy", 0.9)
    behavior.drift(ctx, pip, 0xf02d1, theme.pink, 3)
    behavior.after(ctx, pip, "caught", 0.42, function(now) behavior.hide(ctx, now, function() seek(ctx) end) end)
end

return table.freeze(game)
