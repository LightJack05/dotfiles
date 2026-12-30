--!strict
-- What Pip does and when: visits, moods, speech, blinking. Everything Pip is up to
-- is in one table, ctx.state.pipHere, which the other files read and draw.
-- Counterpart of life/Pip.qml, PipGuest.qml and PipPuppet.qml.

local kit = require("../kit")
local lines = require("../data/pip-lines")
local music = require("../music")
local openPanel = require("../open-panel")
local saved = require("../saved")
local theme = require("../theme")

local behavior = {}

export type Edge = "bottom" | "top" | "left" | "right"

-- Where its foot stands, and the room on both sides along that edge
export type Place = {
    edge: Edge, x: number, y: number, before: number, after: number,
    -- For a panel: what it closes with, what to talk about, and a face to keep
    exit: any?, topic: string?, mirror: string?,
}

-- The Pip that is out on this screen. There is none while it is away.
export type Pip = {
    id: number,
    -- How often each kind of timer was started, so that only the last one counts
    timers: { [string]: number },

    -- Where: in the panel "host", or on an edge of the screen. "spot" is the
    -- place along it from 0 to 1, "at" one in points that somebody knocked at,
    -- and "along" where it was drawn.
    host: string?, edge: Edge?, spot: number?, at: number?, along: number?,
    -- How far it is out, from 0 to 1
    rise: number,
    leaving: boolean?,
    -- What to do after hiding
    run: (() -> ())?,

    -- A face for a moment, one of the moods in body.luau
    mood: string?,
    -- Eyes: 1 is open, and where they look from -1 to 1
    lids: number, lookX: number, lookY: number,
    squash: boolean?,
    dance: number?,
    -- 3 to 1 bites left
    cookie: number?,
    -- Hearts, notes or snores in the air
    drift: { id: number, code: number, tint: string, count: number }?,

    -- What it says, how many letters of it are there, and buttons below
    line: string?, letters: number?, length: number?, gape: boolean?,
    offers: { { any } }?,
    -- What to talk about in this panel, one of the lists in data/pip-lines.luau
    topic: string?,

    -- The pointer is on Pip, or on what it says.
    hover: boolean?, reading: boolean?,
    pokes: number?, stroked: number?,
    -- Being touched does nothing right now.
    busy: boolean?,
}

local sides = { "bottom", "left", "right", "top" }

function behavior.pick(kind: string): string
    local list = (lines :: any)[kind] or lines.quips
    return list[math.random(#list)]
end

-- The point of a box that grows out of this edge
function behavior.towards(edge: Edge): { x: number, y: number }
    return {
        x = if edge == "left" then 0 elseif edge == "right" then 1 else 0.5,
        y = if edge == "top" then 0 elseif edge == "bottom" then 1 else 0.5,
    }
end

-- Runs unless Pip has left or the same kind of timer was started again.
function behavior.after(ctx: any, pip: any, name: string, seconds: number, run: (any) -> ())
    local turn = (pip.timers[name] or 0) + 1
    pip.timers[name] = turn
    local id = pip.id
    omniwm.after(seconds, function()
        local now = ctx.state.pipHere
        if now and now.id == id and now.timers[name] == turn then
            run(now)
        end
    end)
end

function behavior.late(ctx: any): boolean
    local hour = tonumber(os.date("!%H", kit.now(ctx)) :: string) or 12
    return hour >= 23 or hour < 6
end

function behavior.playing(ctx: any): boolean
    local media = ctx.data.media
    return media ~= nil and media.playing
end

function behavior.mood(ctx: any, pip: any, mirror: string?): string
    if pip.mood then
        return pip.mood
    elseif mirror then
        return mirror
    end
    return if behavior.late(ctx) and not pip.line then "sleepy" else "calm"
end

function behavior.feel(ctx: any, pip: any, what: string, seconds: number)
    pip.mood = what
    behavior.after(ctx, pip, "calm", seconds, function(now) now.mood = nil end)
end

-- Hearts, notes and snores drifting away
function behavior.drift(ctx: any, pip: any, code: number, tint: string, count: number)
    pip.drifts = (pip.drifts or 0) + 1
    pip.drift = { id = pip.drifts, code = code, tint = tint, count = count }
    behavior.after(ctx, pip, "drift", 0.9, function(now) now.drift = nil end)
end

-- What to do after hiding goes last.
function behavior.hide(ctx: any, pip: any, run: (() -> ())?)
    pip.leaving, pip.line, pip.run = true, nil, run
    behavior.after(ctx, pip, "gone", 0.24, function(now)
        ctx.state.pipHere = nil
        if now.run then
            (now.run :: () -> ())()
        else
            behavior.wait(ctx)
        end
    end)
end

-- Leaves the border when nobody has touched it for a while. In a panel it only
-- stops talking.
function behavior.stay(ctx: any, pip: any, seconds: number)
    behavior.after(ctx, pip, "stay", seconds, function(now)
        if now.hover or now.reading then
            behavior.stay(ctx, now, 2)
        elseif now.host then
            now.line = nil
        else
            behavior.hide(ctx, now)
        end
    end)
end

-- Three letters at a time, as fast as on Linux with a third of the work
local function typing(ctx: any, pip: any)
    behavior.after(ctx, pip, "type", 0.054, function(now)
        now.letters += 3
        now.gape = now.letters // 6 % 2 == 0
        if now.line and now.letters < now.length then
            typing(ctx, now)
        end
    end)
end

-- With buttons for what it offers: { label, run }
function behavior.say(ctx: any, pip: any, text: string, offers: { { any } }?)
    pip.offers, pip.reading = offers, false
    pip.line, pip.letters, pip.length, pip.gape = text, 0, utf8.len(text) or #text, true
    pip.said = (pip.said or 0) + 1
    typing(ctx, pip)
    if not ctx.state.game then
        behavior.stay(ctx, pip, 3 + 0.055 * #text + (if offers then 6 else 0))
    end
end

-- Blinks, looks around, and dances or snores along.
local function idle(ctx: any, pip: any)
    local dancing = behavior.playing(ctx) and not pip.line and not pip.mood
    -- Four beats, so that the next ones follow without a gap
    behavior.after(ctx, pip, "idle", if dancing then 2 else 1.5 + 2.6 * math.random(), function(now)
        now.lids = 0
        behavior.after(ctx, now, "lids", 0.08, function(open) open.lids = 1 end)
        if not now.hover then
            -- OmniWM doesn't tell where the pointer is, so Pip looks around.
            local there = math.random() < 0.6
            now.lookX = if there then 2 * math.random() - 1 else 0
            now.lookY = if there then 1.2 * math.random() - 0.8 else 0
        end
        if behavior.playing(ctx) and not now.line and not now.mood then
            now.dance = (now.dance or 0) + 1
            behavior.drift(ctx, now, 0xf0387, music.tint, 1)
        elseif behavior.late(ctx) and not now.line and not now.mood then
            behavior.drift(ctx, now, 0, theme.text, 1)
        end
        idle(ctx, now)
    end)
end

local function arrive(ctx: any, pip: any)
    ctx.state.pips = (ctx.state.pips or 0) + 1
    pip.id, pip.timers, pip.lids, pip.lookX, pip.lookY = ctx.state.pips, {}, 1, 0, 0
    ctx.state.pipHere = pip
    idle(ctx, pip)
end

-- Comes when it likes, more often if there is nothing to disturb.
function behavior.wait(ctx: any)
    local state = ctx.state
    local windows = ctx.data.island and ctx.data.island.navigation.windows or {}
    local calm = #windows == 0
    state.pipTimer = (state.pipTimer or 0) + 1
    local timer = state.pipTimer
    omniwm.after(if calm then math.random(25, 70) else math.random(80, 190), function()
        if state.pipTimer == timer then
            if state.pip and not state.pipHere then
                behavior.visit(ctx)
            else
                behavior.wait(ctx)
            end
        end
    end)
end

-- Looks over the border: first only the ears and eyes, then all of it. When
-- somebody waits, it comes at once, and does what it came for.
function behavior.visit(ctx: any, side: string?, at: number?, run: ((any) -> ())?)
    local before = ctx.state.pipHere
    if before then
        if not before.leaving then
            behavior.say(ctx, before, behavior.pick("here"))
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
    -- The volume shows pip in the middle of the bottom.
    if edge == "bottom" and math.abs(spot - 0.5) < 0.17 then
        spot += if spot < 0.5 then -0.17 else 0.17
    elseif edge == "right" then
        spot = 0.5 + spot / 2
    elseif edge == "top" then
        spot *= 0.7
    end
    local pip = { edge = edge, spot = spot, at = at, rise = if run then 1 else 0.62 }
    arrive(ctx, pip)
    if run then
        behavior.after(ctx, pip, "rise", 0.3, run)
    else
        behavior.after(ctx, pip, "rise", 0.95, function(now) now.rise = 1 end)
    end
    if not ctx.state.game then
        behavior.stay(ctx, pip, 7.2)
    end
end

-- What Pip sees in a panel
local function watchPanel(ctx: any, pip: any)
    behavior.after(ctx, pip, "watch", 0.4, function(now)
        if openPanel.name(ctx) ~= now.host then
            ctx.state.pipHere = nil
            behavior.wait(ctx)
            return
        end
        if now.host == "notifications" then
            local count = if ctx.data.notifications then #ctx.data.notifications.items else 0
            if count == 0 and (now.count or 0) > 0 then
                behavior.feel(ctx, now, "happy", 2.6)
                behavior.drift(ctx, now, 0xf1056, theme.yellow, 7)
                behavior.say(ctx, now, behavior.pick("cleared"))
            elseif now.count and count > now.count then
                behavior.feel(ctx, now, "surprised", 1.5)
            end
            now.count = count
        elseif now.host == "emoji" then
            local s = ctx.state.emoji
            local lost = s ~= nil and s.query ~= "" and #s.found == 0
            if lost and not now.lost then
                behavior.feel(ctx, now, "dizzy", 1.5)
                behavior.say(ctx, now, behavior.pick("lost"))
            elseif now.lost and not lost then
                now.line = nil
            end
            now.lost = lost
        end
        watchPanel(ctx, now)
    end)
end

-- Visits a panel that opens. There is only one Pip, so it leaves the border.
function behavior.host(ctx: any, name: string, greeting: string?)
    ctx.state.pipHere, ctx.state.game = nil, nil
    if not ctx.state.pip then
        return
    end
    local pip = { host = name, rise = 1 }
    arrive(ctx, pip)
    watchPanel(ctx, pip)
    if greeting or math.random() < 0.3 then
        behavior.after(ctx, pip, "greet", 0.8, function(now) behavior.say(ctx, now, greeting or behavior.pick(now.topic or "quips")) end)
    end
end

-- The Pip tile in the notifications
function behavior.toggle(ctx: any)
    local state = ctx.state
    saved.toggle(ctx, "pip")
    if not state.pip then
        state.pipHere, state.game = nil, nil
    elseif openPanel.name(ctx) == "notifications" then
        behavior.host(ctx, "notifications", "Hello, world!")
    end
end

function behavior.squeeze(ctx: any, pip: any)
    pip.squash = true
    behavior.after(ctx, pip, "squash", 0.08, function(now) now.squash = false end)
end

return table.freeze(behavior)
