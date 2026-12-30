--!strict
-- Pip lives in the frame and peeks out of any side of it, and visits the panels
-- while they are open, like life/Pip*.qml. Click it, scroll over it to stroke
-- it, or right-click for a cookie or a round of hide and seek. Two knocks on the
-- edge of the screen call it. OmniWM moves everything: the script only runs for a
-- blink, a letter or a new mood, and not at all while Pip is away.

local kit = require("./kit")
local lines = require("./pip-lines")
local music = require("./music")
local theme = require("./theme")

local pip = {}

type Edge = "bottom" | "top" | "left" | "right"
-- Where its foot stands, and the room on both sides along that edge
export type Place = {
    edge: Edge, x: number, y: number, before: number, after: number,
    -- For a panel: what it closes with, what to talk about, and a face to keep
    exit: any?, topic: string?, mirror: string?,
}

local ink = "#1a1d2e"
-- The frame as it looks on a dark window
local dusk = "#191b26"
local tints = { love = "#f0a3d6", sleepy = "#9d95e8", dizzy = "#a6d6a0" }
-- Pip upright: the stage, the edge in it, and how far Pip stands out
local stageWidth, stageHeight, sill, depth = 150, 112, 100, 50
local turns: { [string]: number } = { bottom = 0, top = 180, left = 90, right = -90 }
local sides = { "bottom", "left", "right", "top" }
local appear = { response = 0.3, bounce = 0.42 }
local rubber = { response = 0.34, bounce = 0.72 }
local look = 0.16

local function pick(kind: string): string
    local list = (lines :: any)[kind] or lines.quips
    return list[math.random(#list)]
end

-- Runs unless Pip has left or the same kind of timer was started again.
local function after(ctx: any, up: any, name: string, seconds: number, run: (any) -> ())
    local turn = (up.timers[name] or 0) + 1
    up.timers[name] = turn
    local id = up.id
    omniwm.after(seconds, function()
        local now = ctx.state.pipUp
        if now and now.id == id and now.timers[name] == turn then
            run(now)
        end
    end)
end

local function late(ctx: any): boolean
    local hour = tonumber(os.date("!%H", kit.now(ctx)) :: string) or 12
    return hour >= 23 or hour < 6
end

local function playing(ctx: any): boolean
    local media = ctx.data.media
    return media ~= nil and media.playing
end

local function mood(ctx: any, up: any, mirror: string?): string
    if up.mood then
        return up.mood
    elseif mirror then
        return mirror
    end
    return if late(ctx) and not up.line then "sleepy" else "calm"
end

local function feel(ctx: any, up: any, what: string, seconds: number)
    up.mood = what
    after(ctx, up, "calm", seconds, function(now) now.mood = nil end)
end

-- Hearts, notes and snores drifting away
local function rain(ctx: any, up: any, code: number, tint: string, count: number)
    up.drops = (up.drops or 0) + 1
    up.rain = { id = up.drops, code = code, tint = tint, count = count }
    after(ctx, up, "rain", 0.9, function(now) now.rain = nil end)
end

-- What to do after hiding goes last.
local function hide(ctx: any, up: any, run: (() -> ())?)
    up.leaving, up.line, up.run = true, nil, run
    after(ctx, up, "gone", 0.24, function(now)
        ctx.state.pipUp = nil
        if now.run then
            (now.run :: () -> ())()
        else
            pip.wait(ctx)
        end
    end)
end

-- Leaves the border when nobody has touched it for a while. In a panel it only
-- stops talking.
local function stay(ctx: any, up: any, seconds: number)
    after(ctx, up, "stay", seconds, function(now)
        if now.hover or now.reading then
            stay(ctx, now, 2)
        elseif now.host then
            now.line = nil
        else
            hide(ctx, now)
        end
    end)
end

-- Three letters at a time, as fast as on Linux with a third of the work
local function typing(ctx: any, up: any)
    after(ctx, up, "type", 0.054, function(now)
        now.letters += 3
        now.gape = now.letters // 6 % 2 == 0
        if now.line and now.letters < now.length then
            typing(ctx, now)
        end
    end)
end

-- With buttons for what it offers: { label, run }
local function say(ctx: any, up: any, text: string, offers: { { any } }?)
    up.offers, up.reading = offers, false
    up.line, up.letters, up.length, up.gape = text, 0, utf8.len(text) or #text, true
    up.said = (up.said or 0) + 1
    typing(ctx, up)
    if not ctx.state.game then
        stay(ctx, up, 3 + 0.055 * #text + (if offers then 6 else 0))
    end
end

-- Blinks, looks around, and dances or snores along.
local function live(ctx: any, up: any)
    local dancing = playing(ctx) and not up.line and not up.mood
    -- Four beats, so that the next ones follow without a gap
    after(ctx, up, "live", if dancing then 2 else 1.5 + 2.6 * math.random(), function(now)
        now.lids = 0
        after(ctx, now, "lids", 0.08, function(open) open.lids = 1 end)
        if not now.hover then
            -- OmniWM doesn't tell where the pointer is, so Pip looks around.
            local there = math.random() < 0.6
            now.lookX = if there then 2 * math.random() - 1 else 0
            now.lookY = if there then 1.2 * math.random() - 0.8 else 0
        end
        if playing(ctx) and not now.line and not now.mood then
            now.dance = (now.dance or 0) + 1
            rain(ctx, now, 0xf0387, music.tint, 1)
        elseif late(ctx) and not now.line and not now.mood then
            rain(ctx, now, 0, theme.text, 1)
        end
        live(ctx, now)
    end)
end

local function come(ctx: any, up: any)
    ctx.state.pips = (ctx.state.pips or 0) + 1
    up.id, up.timers, up.lids, up.lookX, up.lookY = ctx.state.pips, {}, 1, 0, 0
    ctx.state.pipUp = up
    live(ctx, up)
end

-- Comes when it likes, more often if there is nothing to disturb.
function pip.wait(ctx: any)
    local state = ctx.state
    local windows = ctx.data.island and ctx.data.island.navigation.windows or {}
    local calm = #windows == 0
    state.pipTimer = (state.pipTimer or 0) + 1
    local timer = state.pipTimer
    omniwm.after(if calm then math.random(25, 70) else math.random(80, 190), function()
        if state.pipTimer == timer then
            if state.pip and not state.pipUp then
                pip.visit(ctx)
            else
                pip.wait(ctx)
            end
        end
    end)
end

-- Looks over the border: first only the ears and eyes, then all of it. When
-- somebody waits, it comes at once, and does what it came for.
function pip.visit(ctx: any, side: string?, at: number?, run: ((any) -> ())?)
    local before = ctx.state.pipUp
    if before then
        if not before.leaving then
            say(ctx, before, pick("here"))
        end
        return
    end
    local edge = side
    while not edge or not table.find(sides, edge) or (not side and edge == ctx.state.pipEdge) do
        edge = sides[math.random(#sides)]
        side = nil
    end
    ctx.state.pipEdge = edge
    local spot = 0.05 + 0.9 * math.random()
    -- The volume shows up in the middle of the bottom.
    if edge == "bottom" and math.abs(spot - 0.5) < 0.17 then
        spot += if spot < 0.5 then -0.17 else 0.17
    elseif edge == "right" then
        spot = 0.5 + spot / 2
    elseif edge == "top" then
        spot *= 0.7
    end
    local up = { edge = edge, spot = spot, at = at, rise = if run then 1 else 0.62 }
    come(ctx, up)
    if run then
        after(ctx, up, "rise", 0.3, run)
    else
        after(ctx, up, "rise", 0.95, function(now) now.rise = 1 end)
    end
    if not ctx.state.game then
        stay(ctx, up, 7.2)
    end
end

-- What Pip sees in a panel
local function news(ctx: any, up: any)
    after(ctx, up, "news", 0.4, function(now)
        if ctx.data.vars.mode ~= now.host then
            ctx.state.pipUp = nil
            pip.wait(ctx)
            return
        end
        if now.host == "notifications" then
            local count = if ctx.data.notifications then #ctx.data.notifications.items else 0
            if count == 0 and (now.count or 0) > 0 then
                feel(ctx, now, "happy", 2.6)
                rain(ctx, now, 0xf1056, theme.yellow, 7)
                say(ctx, now, pick("cleared"))
            elseif now.count and count > now.count then
                feel(ctx, now, "surprised", 1.5)
            end
            now.count = count
        elseif now.host == "emoji" then
            local s = ctx.state.emoji
            local lost = s ~= nil and s.query ~= "" and #s.found == 0
            if lost and not now.lost then
                feel(ctx, now, "dizzy", 1.5)
                say(ctx, now, pick("lost"))
            elseif now.lost and not lost then
                now.line = nil
            end
            now.lost = lost
        end
        news(ctx, now)
    end)
end

-- Visits a panel that opens. There is only one Pip, so it leaves the border.
function pip.host(ctx: any, name: string, greeting: string?)
    ctx.state.pipUp, ctx.state.game = nil, nil
    if not ctx.state.pip then
        return
    end
    local up = { host = name, rise = 1 }
    come(ctx, up)
    news(ctx, up)
    if greeting or math.random() < 0.3 then
        after(ctx, up, "greet", 0.8, function(now) say(ctx, now, greeting or pick(now.topic or "quips")) end)
    end
end

-- The Pip tile in the notifications
function pip.toggle(ctx: any)
    local state = ctx.state
    state.pip = not state.pip
    omniwm.store.set("pip", state.pip)
    if not state.pip then
        state.pipUp, state.game = nil, nil
    elseif ctx.data.vars.mode == "notifications" then
        pip.host(ctx, "notifications", "Hello, world!")
    end
end

local function squeeze(ctx: any, up: any)
    up.squash = true
    after(ctx, up, "squash", 0.08, function(now) now.squash = false end)
end

-- Somebody knocked on an edge of the screen.
function pip.knock(ctx: any, edge: string, at: number)
    local state = ctx.state
    local up = state.pipUp
    if not state.pip or state.game or (up and up.host) then
        return
    end
    if up and not up.leaving and up.edge == edge and math.abs((up.along or 0) - at) < 100 then
        squeeze(ctx, up)
        feel(ctx, up, "happy", 1.6)
        say(ctx, up, pick("here"))
        return
    end
    local function answer()
        pip.visit(ctx, edge, at, function(now)
            feel(ctx, now, "happy", 1.8)
            say(ctx, now, pick("answers"))
        end)
    end
    if not up then
        answer()
    elseif up.leaving then
        up.run = answer
    else
        hide(ctx, up, answer)
    end
end

-- The pointer bumped into an edge. Twice at the same place is a knock.
local function bump(ctx: any, edge: string, at: number)
    local state = ctx.state
    local last = state.bump
    if last and last.edge == edge and math.abs(last.at - at) < 120 then
        state.bump = nil
        pip.knock(ctx, edge, at)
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
function pip.doors(ctx: any, g: any): { any }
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
                    pip.knock(next, edge, place(event))
                end
            end,
        }, x, y))
    end
    return list
end

-- Hide and seek: it shows up somewhere for a moment, five times.
local rounds = 5

local function seek(ctx: any)
    local game = ctx.state.game
    if not game then
        pip.wait(ctx)
        return
    end
    game.round += 1
    if game.round <= rounds then
        pip.visit(ctx, nil, nil, function(now)
            -- Too slow
            after(ctx, now, "slow", 1.5, function(late) hide(ctx, late, function() seek(ctx) end) end)
        end)
        return
    end
    local score = game.caught
    ctx.state.game = nil
    pip.visit(ctx, nil, nil, function(now)
        feel(ctx, now, if score == rounds then "love" else "happy", 3.5)
        if score == rounds then
            rain(ctx, now, 0xf02d1, theme.pink, 7)
        else
            rain(ctx, now, 0xf1056, theme.yellow, 7)
        end
        say(ctx, now, if score == rounds then `{score} of {rounds}! You're faster than my event loop.`
            elseif score > 2 then `{score} of {rounds}. All tests passed. Well, most.`
            else `{score} of {rounds}. I'd blame the latency.`)
    end)
end

local function play(ctx: any, up: any)
    ctx.state.game = { round = 0, caught = 0 }
    up.busy = true
    -- Forget about leaving.
    up.timers.stay = (up.timers.stay or 0) + 1
    feel(ctx, up, "happy", 2.5)
    say(ctx, up, `Hide and seek! Catch me {rounds} times. Ready?`)
    after(ctx, up, "begin", 2.6, function(now) hide(ctx, now, function() seek(ctx) end) end)
end

local function tagged(ctx: any, up: any)
    if up.busy then
        return
    end
    up.busy = true
    up.timers.slow = (up.timers.slow or 0) + 1
    ctx.state.game.caught += 1
    squeeze(ctx, up)
    feel(ctx, up, "happy", 0.9)
    rain(ctx, up, 0xf02d1, theme.pink, 3)
    after(ctx, up, "caught", 0.42, function(now) hide(ctx, now, function() seek(ctx) end) end)
end

local function poke(ctx: any)
    local up = ctx.state.pipUp
    if not up or up.leaving or up.cookie then
        return
    end
    if ctx.state.game then
        tagged(ctx, up)
        return
    end
    squeeze(ctx, up)
    up.pokes = (up.pokes or 0) + 1
    after(ctx, up, "rest", 0.7, function(now) now.pokes = 0 end)
    if up.pokes == 4 then
        feel(ctx, up, "dizzy", 2.6)
        say(ctx, up, pick("dizzy"))
    elseif up.pokes == 1 then
        feel(ctx, up, "happy", 1.4)
        say(ctx, up, pick(if up.topic and math.random() < 0.6 then up.topic elseif playing(ctx) and math.random() < 0.3 then "music" else "quips"))
    end
end

local function stroke(ctx: any, event: any)
    local up = ctx.state.pipUp
    if not up or up.leaving or up.cookie or ctx.state.game or up.mood == "love" then
        return
    end
    up.stroked = (up.stroked or 0) + math.abs(kit.steps(event))
    if up.stroked > 2 then
        up.stroked = 0
        feel(ctx, up, "love", 2.4)
        rain(ctx, up, 0xf02d1, theme.pink, 5)
        if not up.line then
            say(ctx, up, pick("purrs"))
        end
    end
end

-- Three bites
local function chew(ctx: any, up: any, left: number)
    up.cookie, up.gape = math.ceil(left / 5), left % 2 == 0
    after(ctx, up, "chew", 0.1, function(now)
        if left > 1 then
            chew(ctx, now, left - 1)
            return
        end
        now.cookie = nil
        feel(ctx, now, "love", 2.6)
        rain(ctx, now, 0xf02d1, theme.pink, 4)
        say(ctx, now, pick("cookies"))
    end)
end

local function feed(ctx: any)
    local up = ctx.state.pipUp
    if up and not up.leaving and not up.cookie then
        up.line, up.mood = nil, nil
        stay(ctx, up, 6)
        chew(ctx, up, 15)
    end
end

local function menu(ctx: any)
    local up = ctx.state.pipUp
    if not up or up.leaving or up.cookie or ctx.state.game then
        return
    elseif up.host then
        feed(ctx)
        return
    end
    say(ctx, up, "At your service. What will it be?", {
        { "Cookie", feed }, { "Play", function(next) play(next, next.state.pipUp) end }, { "Shoo", function(next) hide(next, next.state.pipUp) end },
    })
end

local function hover(ctx: any, event: any)
    local up = ctx.state.pipUp
    if not up then
        return
    end
    up.hover = event.phase == "began"
    if up.hover then
        up.lookX, up.lookY, up.stroked = 0, -0.5, 0
        if mood(ctx, up) == "sleepy" then
            feel(ctx, up, "surprised", 0.9)
        end
    end
end

-- Hops to the music, two a second. OmniWM plays all four by itself.
local function dance(count: number): any
    local samples = {}
    for index = 0, 79 do
        local t = index % 20 / 20 * 0.5
        samples[index + 1] = if t < 0.16 then -5 * (1 - (1 - t / 0.16) ^ 2) elseif t < 0.32 then -5 * (1 - ((t - 0.16) / 0.16) ^ 2) else 0
    end
    return { key = "dance-" .. count, duration = 2, dy = samples }
end

local function face(up: any, now: string, tint: string): any
    local arched = now == "happy" or now == "love"
    local wide = now == "surprised"
    local talking = up.line ~= nil and up.letters < up.length
    local parts: { [any]: any } = kit.at({
        key = "face", w = 66, h = depth, animate = look,
    }, (stageWidth - 66) / 2 + up.lookX * 5, 0)
    for _, side in { -1, 1 } do
        local left = 33 + side * 14 - 6
        local curve = if arched then "M 1 10 Q 6 1 11 10" elseif now == "sleepy" then "M 1 8 Q 6 13 11 8"
            elseif now == "dizzy" then "M 2 4 L 10 12 M 10 4 L 2 12" else nil
        if curve then
            parts[#parts + 1] = ui.path(kit.at({ key = `curve{side}`, w = 12, h = 15, border = ink, borderWidth = 2.6, fill = 0, d = curve }, left, 15))
        else
            local w, h = if wide then 14 else 12, math.max(2, (if wide then 18 else 15) * up.lids)
            parts[#parts + 1] = ui.stack(kit.at({
                key = `eye{side}`, w = w, h = h, radius = w / 2, fill = ink, animate = 0.07,
                -- Two sparks, which move with the eyes
                ui.box(kit.at({ key = "spark", w = 5, h = 5, radius = 2.5, fill = "#ffffff", opacity = up.lids, animate = look },
                    2 + up.lookX, 2.5 + up.lookY)),
                ui.box(kit.at({ key = "glint", w = 2.5, h = 2.5, radius = 1.25, fill = "#ffffffcc", opacity = up.lids, animate = look },
                    w - 5 + up.lookX, h - 6 + up.lookY)),
            }, left + 6 - w / 2, 22.5 - h / 2))
        end
        parts[#parts + 1] = ui.box(kit.at({ key = `cheek{side}`, w = 10, h = 5.5, radius = 2.75, fill = theme.pink,
            opacity = if arched then 0.85 else 0.5, animate = theme.quick }, left + (if side < 0 then -7 else 9), 30))
    end
    if talking or wide or up.cookie then
        local w, h = 8, if up.gape then 8 else 3
        if wide and not talking then
            w, h = 6, 7
        end
        parts[#parts + 1] = ui.box(kit.at({ key = "mouth", w = w, h = h, radius = math.min(3.5, h / 2), fill = "#5c2342", animate = 0.08 }, 33 - w / 2, 28))
    else
        parts[#parts + 1] = ui.path(kit.at({ key = "smile", w = 12, h = 6, border = ink, borderWidth = 2, fill = 0,
            d = if now == "dizzy" then "M 1 3 Q 3.5 0 6 3 Q 8.5 6 11 3" else "M 1 1 Q 3.5 6 6 1.5 Q 8.5 6 11 1" }, 27, 27))
    end
    if up.cookie then
        parts[#parts + 1] = ui.stack(kit.at({ key = "cookie", w = 24, h = 24, scale = up.cookie / 3, animate = 0.06,
            kit.icon(0xf0198, { size = 19, w = 24, h = 24, color = "#e0a868" }).node }, 21, 23))
    end
    return ui.stack(parts :: any)
end

-- All of Pip, standing upright
local function body(ctx: any, up: any, now: string): any
    local tint = (tints :: any)[now] or "#86a8ff"
    local squash = if up.squash then 0.3 else 0
    local half = 33 * (1 + squash * 0.7)
    local crown = sill - depth * (1 - squash)
    local motion: any = if up.squash then 0.08 else rubber
    local middle = stageWidth / 2
    local top = theme.lighter(tint, 1.1)
    local perk = if up.hover or now == "surprised" then 1 elseif now == "sleepy" or now == "dizzy" then -1 else 0

    local figure: { [any]: any } = kit.at({ key = "figure", w = stageWidth, h = stageHeight }, 0, 0)
    for _, side in { -1, 1 } do
        -- Turns around its lower end.
        local angle = side * (21 - 13 * perk)
        local lean = math.rad(angle)
        figure[#figure + 1] = ui.stack(kit.at({
            key = `ear{side}`, w = 17, h = 27, radius = 8.5, fill = theme.lighter(tint, 1.06), rotate = angle, animate = motion,
            ui.box({ dy = -1.5, w = 7, h = 14, radius = 3.5, fill = theme.alpha(theme.pink, 0.55) }),
        }, middle + side * half * 0.6 - 8.5 + 13.5 * math.sin(lean), crown - 11 + 13.5 * (1 - math.cos(lean))))
    end
    -- The head is round, and below it the color fades into the frame. OmniWM has
    -- no gradients, so these are strips. Each one reaches down below the next, as
    -- gaps would show in motion, and below the edge for the hops.
    local fade = 14
    figure[#figure + 1] = ui.box(kit.at({ key = "head", w = 2 * half, h = sill - fade - crown, radius = 25, fill = top, animate = motion }, middle - half, crown))
    local from, steps = crown + 18, 6
    local each = (sill - fade - from) / steps
    for index = 1, steps do
        figure[#figure + 1] = ui.box(kit.at({ key = "belly" .. index, w = 2 * half, h = each + 1,
            fill = theme.mix(top, tint, index / steps), animate = motion }, middle - half, from + (index - 1) * each))
    end
    for index = 1, fade do
        figure[#figure + 1] = ui.box(kit.at({ key = "foot" .. index, w = 2 * half, h = fade + 12 - index, fill = theme.mix(tint, dusk, (index - 0.5) / fade), animate = motion },
            middle - half, sill - fade + index - 1))
    end
    figure[#figure + 1] = ui.stack(kit.at({ key = "head-front", w = stageWidth, h = depth, animate = motion, face(up, now, tint) }, 0, crown + up.lookY * 3.5))
    if playing(ctx) then
        local x = half + 1
        figure[#figure + 1] = ui.path(kit.at({ key = "band", w = stageWidth, h = 40, border = "#262a3b", borderWidth = 4, fill = 0, animate = motion,
            d = `M {middle - x} 33 C {middle - x} 0 {middle + x} 0 {middle + x} 33` }, 0, crown - 9))
        for _, side in { -1, 1 } do
            figure[#figure + 1] = ui.box(kit.at({ key = `cup{side}`, w = 10, h = 19, radius = 5, fill = music.tint, border = "#262a3b", borderWidth = 2,
                animate = motion }, middle + side * x - 5, crown + 16))
        end
    end
    if up.dance and playing(ctx) and not up.line then
        figure.pulse = dance(up.dance)
    end

    local rise = if up.leaving then -0.6 else up.rise
    local delay = if up.host then 0.33 else 0
    local stage: { [any]: any } = kit.at({ key = "stage", w = stageWidth, h = stageHeight }, 0, 0)
    -- Nothing shows below the edge it comes out of.
    stage[1] = ui.path({ align = "topLeading", w = stageWidth, h = stageHeight, mask = true, fill = "#ffffff", d = `M 0 0 H {stageWidth} V {sill} H 0 Z` })
    stage[2] = ui.stack(kit.at({
        key = "rise", w = stageWidth, h = stageHeight, animate = if up.leaving then theme.leave else appear,
        appear = { dy = 60, delay = delay, animate = appear },
        ui.stack(figure :: any),
    }, 0, depth * (1 - rise)))
    local whole: { [any]: any } = { ui.stack(stage :: any) }
    -- Paws holding on to the edge
    for _, side in { -1, 1 } do
        local h = if up.leaving then 0 else 10
        whole[#whole + 1] = ui.box(kit.at({
            key = `paw{side}`, w = 15, h = h, radius = 5, fill = theme.lighter(tint, 1.14), animate = theme.leave,
            appear = { opacity = 0, dy = 5, delay = delay + 0.1, animate = theme.bounce },
        }, middle + side * 19 - 7.5, sill - 0.7 * h))
    end
    return whole
end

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

local function bubble(ctx: any, g: any, up: any, place: Place): any
    local rows, width, height = wrap(ctx, up.line)
    -- Buttons for what it offers
    local buttons: kit.Part? = nil
    if up.offers then
        local parts = {}
        for index, offer in up.offers do
            local label = kit.label(ctx, offer[1], { size = 12, h = 26, color = if index == 1 then theme.accentText else theme.text })
            parts[index] = kit.canvas({
                key = "offer-" .. index, w = label.w + 20, h = 26, radius = theme.radiusSmall, cursor = "pointer",
                fill = if index == 1 then theme.accent else theme.raised, hover = if index == 1 then theme.lighter(theme.accent, 1.15) else theme.hover,
                hoverAnimate = theme.quick, pressScale = 0.92, pressAnimate = theme.bounce,
                onClick = function(next)
                    local now = next.state.pipUp
                    if now and now.id == up.id and not now.leaving then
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
    local texts: { [any]: any } = kit.at({ w = w, h = h, radius = theme.radius, fill = fill, border = theme.outline, borderWidth = 1 }, 0, 0)
    local left = up.letters
    for index, row in rows do
        local length = utf8.len(row) or #row
        local shown = if left >= length then row elseif left <= 0 then "" else string.sub(row, 1, (utf8.offset(row, left + 1) or 1) - 1)
        left -= length + 1
        texts[index] = ui.text(kit.at({ key = "row" .. index, text = shown, font = theme.font, size = theme.fontSize, weight = "medium", color = theme.text }, theme.padding, 10 + (index - 1) * height))
    end
    if buttons then
        texts[#texts + 1] = ui.stack(kit.at({ key = "offers", w = buttons.w, h = 26, buttons.node }, theme.padding, textHeight + 20))
    end
    local anchor = { x = if edge == "left" then 0 elseif edge == "right" then 1 else 0.5, y = if edge == "top" then 0 elseif edge == "bottom" then 1 else 0.5 }
    return ui.stack(kit.at({
        key = "bubble-" .. up.said, w = w, h = h,
        -- Doesn't leave while somebody is reading.
        onHover = function(next, event)
            if next.state.pipUp then
                next.state.pipUp.reading = event.phase == "began"
            end
        end,
        appear = { opacity = 0, scale = 0.6, anchor = anchor, animate = theme.bounce },
        exit = { opacity = 0, scale = 0.8, anchor = anchor, animate = theme.leave },
        -- The tip pointing at Pip
        ui.box(kit.at({ w = 13, h = 13, radius = 2, rotate = 45, fill = fill }, tipX, tipY)),
        ui.stack(texts :: any),
    }, x, y))
end

-- Where Pip is, if it is here
function pip.place(ctx: any, g: any, panel: string?, there: Place?): Place?
    local up = ctx.state.pipUp
    if not up or up.host ~= panel or (panel and not there) then
        return nil
    end
    local w, h = g.size.w, g.size.h
    local place = there
    if not place then
        local edge: Edge = up.edge
        local upright = edge == "bottom" or edge == "top"
        -- Clear of the rounded corners
        local spot = if upright then math.clamp(up.at or up.spot * w, 56, w - 56) else math.clamp(up.at or up.spot * h, g.bar + 56, h - 56)
        up.along = spot
        local spotted: Place = {
            edge = edge, before = if upright then spot else spot - g.bar, after = (if upright then w else h) - spot,
            x = if upright then spot elseif edge == "left" then g.inner.x else g.inner.x + g.inner.w,
            y = if not upright then spot elseif edge == "top" then g.bar else g.inner.y + g.inner.h,
        }
        place = spotted
    end
    return place
end

-- A bit of glass at its foot, so that the edge of the frame curves up to Pip
function pip.foot(ctx: any, at: Place): any?
    local up = ctx.state.pipUp
    if up.leaving then
        return nil
    end
    local out, into, half = 9, 12, 31
    local upright = at.edge == "bottom" or at.edge == "top"
    local x = if upright then at.x - half elseif at.edge == "left" then at.x - into else at.x - out
    local y = if not upright then at.y - half elseif at.edge == "top" then at.y - into else at.y - out
    return ui.shape({
        key = "pip-" .. up.id, align = "topLeading", dx = x, dy = y, w = if upright then 2 * half else out + into, h = if upright then out + into else 2 * half,
        radius = 4, reveal = { response = 0.3, bounce = 0.2, delay = if up.host then 0.33 else 0 },
        morph = {
            anchor = { x = if at.edge == "left" then 0 elseif at.edge == "right" then 1 else 0.5, y = if at.edge == "top" then 0 elseif at.edge == "bottom" then 1 else 0.5 },
            stops = { if upright then { at = 0, h = 0.3 } else { at = 0, w = 0.3 }, { at = 1 } },
        },
    } :: any)
end

function pip.draw(ctx: any, g: any, at: Place): any
    local up = ctx.state.pipUp
    local w, h = g.size.w, g.size.h
    up.topic = at.topic
    local now = mood(ctx, up, at.mirror)

    -- The stage turns around its middle, which is this far from the foot.
    local away = sill - stageHeight / 2
    local outX = if at.edge == "left" then 1 elseif at.edge == "right" then -1 else 0
    local outY = if at.edge == "top" then 1 elseif at.edge == "bottom" then -1 else 0
    local figure: { [any]: any } = kit.at({ key = "pip", w = stageWidth, h = stageHeight, rotate = turns[at.edge], decorative = true },
        at.x + outX * away - stageWidth / 2, at.y + outY * away - stageHeight / 2)
    for index, part in body(ctx, up, now) do
        figure[index] = part
    end
    local tree: { [any]: any } = kit.at({ key = "pip-" .. up.id, w = w, h = h, exit = at.exit }, 0, 0)
    tree[1] = ui.stack(figure :: any)

    local rain: any = up.rain
    if rain then
        for index = 0, rain.count - 1 do
            local way = 45 + index * 17 % 30
            local aside = if rain.count == 1 then 26 else (index - (rain.count - 1) / 2) * 17
            local size = 13 + index * 5 % 8
            local dx, dy = outX * (64 + way) + (if outX == 0 then aside else 0), outY * (64 + way) + (if outY == 0 then aside - 10 else 0)
            tree[#tree + 1] = ui.stack(kit.at({
                key = `drop-{rain.id}-{index}`, w = 24, h = 24, decorative = true,
                appear = { opacity = 0, dx = -outX * way, dy = -outY * way + (if outY == 0 then 10 else 0), animate = { duration = 1.3, curve = "easeOut" } },
                exit = { opacity = 0, dx = outX * 12, dy = outY * 12, animate = 0.45 },
                if rain.code == 0 then kit.label(ctx, "z", { size = size, weight = "bold", color = rain.tint }).node
                    else kit.icon(rain.code, { size = size, color = rain.tint } :: any).node,
            }, at.x + dx - 12, at.y + dy - 12))
        end
    end
    if up.line then
        tree[#tree + 1] = bubble(ctx, g, up, at)
    end
    -- What takes the pointer stands still and upright.
    local wide, tall = if outX == 0 then 74 else 62, if outX == 0 then 62 else 74
    tree[#tree + 1] = ui.stack(kit.at({
        key = "touch", w = wide, h = tall, cursor = "pointer",
        onClick = poke, onRightClick = menu, onHover = hover, onScroll = stroke,
    }, at.x + outX * wide / 2 - wide / 2, at.y + outY * tall / 2 - tall / 2))
    return ui.stack(tree :: any)
end

return table.freeze(pip)
