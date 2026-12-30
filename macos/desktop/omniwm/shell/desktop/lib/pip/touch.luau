--!strict
-- What happens when Pip is clicked, scrolled over, right-clicked or pointed at.

local behavior = require("./behavior")
local game = require("./game")
local kit = require("../kit")
local theme = require("../theme")

local touch = {}

function touch.poke(ctx: any)
    local pip = ctx.state.pipHere
    if not pip or pip.leaving or pip.cookie then
        return
    end
    if ctx.state.game then
        game.tagged(ctx, pip)
        return
    end
    behavior.squeeze(ctx, pip)
    pip.pokes = (pip.pokes or 0) + 1
    behavior.after(ctx, pip, "rest", 0.7, function(now) now.pokes = 0 end)
    if pip.pokes == 4 then
        behavior.feel(ctx, pip, "dizzy", 2.6)
        behavior.say(ctx, pip, behavior.pick("dizzy"))
    elseif pip.pokes == 1 then
        behavior.feel(ctx, pip, "happy", 1.4)
        local kind = "quips"
        if pip.topic and math.random() < 0.6 then
            kind = pip.topic
        elseif behavior.playing(ctx) and math.random() < 0.3 then
            kind = "music"
        end
        behavior.say(ctx, pip, behavior.pick(kind))
    end
end

function touch.stroke(ctx: any, event: any)
    local pip = ctx.state.pipHere
    if not pip or pip.leaving or pip.cookie or ctx.state.game or pip.mood == "love" then
        return
    end
    pip.stroked = (pip.stroked or 0) + math.abs(kit.steps(event))
    if pip.stroked > 2 then
        pip.stroked = 0
        behavior.feel(ctx, pip, "love", 2.4)
        behavior.drift(ctx, pip, 0xf02d1, theme.pink, 5)
        if not pip.line then
            behavior.say(ctx, pip, behavior.pick("purrs"))
        end
    end
end

-- Three bites
local function chew(ctx: any, pip: any, left: number)
    pip.cookie, pip.gape = math.ceil(left / 5), left % 2 == 0
    behavior.after(ctx, pip, "chew", 0.1, function(now)
        if left > 1 then
            chew(ctx, now, left - 1)
            return
        end
        now.cookie = nil
        behavior.feel(ctx, now, "love", 2.6)
        behavior.drift(ctx, now, 0xf02d1, theme.pink, 4)
        behavior.say(ctx, now, behavior.pick("cookies"))
    end)
end

local function feed(ctx: any)
    local pip = ctx.state.pipHere
    if pip and not pip.leaving and not pip.cookie then
        pip.line, pip.mood = nil, nil
        behavior.stay(ctx, pip, 6)
        chew(ctx, pip, 15)
    end
end

function touch.menu(ctx: any)
    local pip = ctx.state.pipHere
    if not pip or pip.leaving or pip.cookie or ctx.state.game then
        return
    elseif pip.host then
        feed(ctx)
        return
    end
    behavior.say(ctx, pip, "At your service. What will it be?", {
        { "Cookie", feed },
        { "Play", function(next) game.play(next, next.state.pipHere) end },
        { "Shoo", function(next) behavior.hide(next, next.state.pipHere) end },
    })
end

function touch.hover(ctx: any, event: any)
    local pip = ctx.state.pipHere
    if not pip then
        return
    end
    pip.hover = event.phase == "began"
    if pip.hover then
        pip.lookX, pip.lookY, pip.stroked = 0, -0.5, 0
        if behavior.mood(ctx, pip) == "sleepy" then
            behavior.feel(ctx, pip, "surprised", 0.9)
        end
    end
end

return table.freeze(touch)
