--!strict
-- What grows out of the bottom border for a moment: the volume, the brightness
-- or the track, like services/Osd.qml. The media keys come from init.luau.

local audio = require("./audio")
local kit = require("./kit")
local music = require("./music")
local theme = require("./theme")

local osd = {}

local function flash(ctx: any, kind: string, seconds: number)
    local state = ctx.state
    state.osd = kind
    state.osdTimer = (state.osdTimer or 0) + 1
    local timer = state.osdTimer
    omniwm.after(seconds, function()
        if state.osdTimer == timer then
            state.osd = nil
        end
    end)
end

-- What a media key does
function osd.key(ctx: any, key: string)
    local data = ctx.data
    if key == "volume-up" or key == "volume-down" then
        audio.change(data, if key == "volume-up" then 5 else -5)
        flash(ctx, "volume", 1.4)
    elseif key == "mute" then
        omniwm.run("volume mute")
        flash(ctx, "volume", 1.4)
    elseif key == "brightness-up" or key == "brightness-down" then
        local now = data.brightness
        if now and now.available then
            audio.setBrightness(math.clamp(now.value / 100 + (if key == "brightness-up" then 0.05 else -0.05), 0, 1))
            -- Only here: macOS also changes it by itself all the time.
            flash(ctx, "brightness", 1.4)
        end
    elseif key == "play" then
        omniwm.run("media toggle")
    elseif key == "next" or key == "previous" then
        omniwm.run("media " .. key)
        -- Players only report a new track, not which way it went.
        ctx.state.skip = { key = key, before = os.time() + 3 }
    end
end

local function reading(media: any): any
    return if media then { id = media.title .. "\n" .. media.artist, playing = media.playing, media = media } else nil
end

-- Seconds that were left of a track, to tell an ended from a skipped one
local function left(media: any): number
    if not media.duration or media.duration <= 0 then
        return math.huge
    end
    local passed = if media.playing then (os.time() - media.sampledAt) * media.rate else 0
    return media.duration - (media.elapsed or 0) - passed
end

-- Shows the track when it was changed or paused, by whatever. One that follows
-- by itself is only announced if wanted.
local function announce(ctx: any)
    local state = ctx.state
    local before, now = state.track, reading(ctx.data.media)
    state.track = now
    if not before or not now or ctx.data.media.title == "" then
        return
    elseif before.id ~= now.id then
        local skip = if state.skip and os.time() < state.skip.before then state.skip.key else nil
        local ended = left(before.media) < 3
        state.skip = nil
        if skip or not ended or state.announce then
            state.osdAction = if skip == "previous" then 0xf04ae elseif skip or not ended then 0xf04ad else 0xf075a
            flash(ctx, "track", 2.6)
        end
    elseif before.playing ~= now.playing then
        state.osdAction = if now.playing then 0xf040a else 0xf03e4
        flash(ctx, "track", 2.6)
    end
end

-- Looks for changes, with every render.
function osd.watch(ctx: any)
    local state, data = ctx.state, ctx.data
    if data.volume then
        local sound = `{math.round(data.volume)} {data.muted}`
        local device = ""
        for _, output in data.outputs or {} do
            device = if output.default then output.id else device
        end
        if state.device ~= device then
            -- Another one has its own volume, which arrives a moment later.
            state.device, state.deviceSettles = device, true
            omniwm.after(0.7, function() state.deviceSettles = nil end)
        end
        if state.sound and state.sound ~= sound and not state.deviceSettles then
            flash(ctx, "volume", 1.4)
        end
        state.sound = sound
    end
    local now, before = reading(data.media), state.track
    if (now and now.id) == (before and before.id) and (now and now.playing) == (before and before.playing) then
        -- Keeps up with seeking.
        state.track = now
    elseif not state.trackWaits then
        -- Title and artist may arrive one after the other, and skipping pauses for
        -- a moment. Look at the result once that has settled.
        state.trackWaits = true
        omniwm.after(0.26, function()
            state.trackWaits = nil
            announce(ctx)
        end)
    end
end

function osd.surface(ctx: any, g: any, taken: { [string]: boolean }): any
    local kind = ctx.state.osd
    -- An open popout or the player shows it already.
    if not kind or taken[kind] then
        return nil
    end
    local width, height = 300, 56
    local part: kit.Part
    local data = ctx.data
    if kind == "track" then
        local media = data.media
        if not media then
            return nil
        end
        width, height = 380, 72
        local room = width - 72 - 62
        part = kit.canvas({ w = width, h = height }, {
            { music.cover(ctx, 48, theme.radiusSmall), 12, 12 },
            { kit.column(room, 2, {
                kit.label(ctx, media.title, { size = 14, w = room }),
                kit.label(ctx, if media.artist ~= "" then media.artist else media.app, { size = 12, w = room, color = theme.textDim }),
            }), 72, 18 },
            { { node = ui.stack({ w = 34, h = 34, radius = 17, fill = music.tint,
                kit.icon(ctx.state.osdAction or 0xf075a, { size = 18, color = theme.accentText }).node }), w = 34, h = 34 }, width - 50,
                    19 },
        })
    else
        local volume = kind == "volume"
        local value = if volume then data.volume or 0 else data.brightness and data.brightness.value or 0
        part = kit.canvas({ w = width, h = height }, { { kit.level(ctx, 272, {
            key = "osd-level", value = value / 100, icon = if volume then audio.icon(value, data.muted) else audio.brightnessIcon(value),
            fill = if not volume then theme.yellow elseif data.muted then theme.textDim else theme.accent,
        }), 14, 14 } })
    end
    return {
        key = "osd", content = kind, edge = "bottom", part = part,
        rect = { x = (g.size.w - width) / 2, y = g.size.h - theme.border - height, w = width, h = height },
    }
end

return table.freeze(osd)
