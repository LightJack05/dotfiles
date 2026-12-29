--!strict
-- What grows out of the bottom border for a moment: the volume, the brightness
-- or the track. Karabiner turns the media keys into F13 to F20, so that macOS
-- doesn't show its own, and init.luau sends them here.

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
            flash(ctx, "brightness", 1.4)
        end
    elseif key == "play" or key == "next" or key == "previous" then
        omniwm.run("media " .. (if key == "play" then "toggle" else key))
        ctx.state.osdAction = if key == "next" then 0xf04ad elseif key == "previous" then 0xf04ae
            elseif data.media and data.media.playing then 0xf03e4 else 0xf040a
        flash(ctx, "track", 2.6)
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
                kit.icon(ctx.state.osdAction or 0xf075a, { size = 18, color = theme.accentText }).node }), w = 34, h = 34 }, width - 50, 19 },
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
