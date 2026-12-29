--!strict
-- What is playing, for the bar, the popout, the player and the OSD
local kit = require("./kit")
local theme = require("./theme")

local music = {}

-- On Linux this comes from the cover, whose pixels can't be read here.
music.tint = theme.pink

function music.position(ctx: any): number
    local media = ctx.data.media
    if not media then
        return 0
    end
    local position = media.elapsed or 0
    if media.playing then
        position += math.max(0, ctx.data.seconds - media.sampledAt) * media.rate
    end
    return if media.duration then math.min(position, media.duration) else position
end

function music.cover(ctx: any, size: number, radius: number): kit.Part
    local media = ctx.data.media
    return {
        node = ui.stack({
            w = size, h = size, radius = radius, fill = theme.raised,
            kit.icon(0xf075a, { size = size * 0.35, color = music.tint, w = size, h = size }).node,
            if media and media.artwork then ui.image({ image = media.artwork, w = size, h = size, radius = radius }) else nil,
        } :: any),
        w = size, h = size,
    }
end

function music.seekBar(ctx: any, width: number, thickness: number): kit.Part
    local media = ctx.data.media
    local duration = media and media.duration
    if not duration or duration <= 0 then
        return kit.space(width, 16)
    end
    return {
        node = ui.stack({
            key = "seek", w = width, h = 16, cursor = "pointer",
            onClick = function(_: any, event: any)
                if event.x then
                    omniwm.run(`media seek {math.floor(math.clamp(event.x / width, 0, 1) * duration)}`)
                end
            end,
            ui.stack({
                w = width, h = thickness, radius = thickness / 2, fill = theme.hover,
                ui.box({ key = "level", align = "leading", w = width * music.position(ctx) / duration, h = thickness,
                    radius = thickness / 2, fill = music.tint, animate = { duration = 1, curve = "linear" } }),
            }),
        }),
        w = width, h = 16,
    }
end

function music.buttons(ctx: any, size: number): kit.Part
    local media = ctx.data.media
    local there = media ~= nil
    return kit.row(6, {
        kit.iconButton({ code = 0xf04ae, size = size, enabled = there, onClick = "media previous", key = "previous" }),
        kit.iconButton({
            code = if there and media.playing then 0xf03e4 else 0xf040a, size = size + 6, round = true, fill = music.tint,
            color = theme.accentText, enabled = there, onClick = "media toggle", key = "play",
        }),
        kit.iconButton({ code = 0xf04ad, size = size, enabled = there, onClick = "media next", key = "next" }),
    })
end

function music.times(ctx: any): (string, string)
    local media = ctx.data.media
    if not media or not media.duration then
        return "", ""
    end
    return kit.time(music.position(ctx)), kit.time(media.duration)
end

return table.freeze(music)
