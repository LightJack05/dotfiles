--!strict
-- The big player, growing out of the bottom border with the spectrum behind it,
-- like music/PlayerWindow.qml. Its keys are the mode "player" of init.luau.

local audio = require("../audio")
local kit = require("../kit")
local music = require("../music")
local saved = require("../saved")
local theme = require("../theme")

local boxWidth, boxHeight = 640, 226

return function(ctx: any, g: any): any
    local media = ctx.data.media
    local width = boxWidth - 226 - 24
    local passed, total = music.times(ctx)
    local dim = { size = 11, color = theme.textDim, h = 16 }
    local ends = kit.label(ctx, total, dim)
    local about = {}
    if media then
        for _, text in { media.artist, media.album } do
            if text ~= "" then
                about[#about + 1] = text
            end
        end
    end
    local buttons = music.buttons(ctx, 36)
    local volume = ctx.data.volume
    local controls = { { buttons, 0, 1 } }
    if volume then
        controls[2] = { kit.icon(audio.icon(volume, ctx.data.muted), { h = 44,
            color = if ctx.data.muted then theme.red else theme.textDim }), buttons.w + 16, 0 }
        controls[3] = { kit.label(ctx, `{math.round(volume)}%`, { h = 44, size = 12, color = theme.textDim }), buttons.w + 42, 0 }
    end
    local announce = kit.label(ctx, "Announce tracks", { h = 44, size = 12, color = theme.textDim })
    controls[#controls + 1] = { announce, width - 50 - announce.w, 0 }
    controls[#controls + 1] = { kit.toggle("announce", ctx.state.announce, function(next) saved.toggle(next, "announce") end),
        width - 40, 11 }
    local texts = kit.column(width, 6, {
        kit.label(ctx, if media then (if media.title ~= "" then media.title else "Unknown title") else "Nothing is playing",
            { size = 21, weight = "bold", w = width }),
        kit.label(ctx, if #about > 0 then table.concat(about, "  ·  ") elseif media then media.app else "",
            { w = width, color = theme.textDim }),
        kit.space(1, 4),
        music.seekBar(ctx, width, 7),
        kit.canvas({ w = width, h = 16 }, { { kit.label(ctx, passed, dim), 0, 0 }, { ends, width - ends.w, 0 } }),
        kit.canvas({ w = width, h = 44 }, controls),
    })
    local x, y = (g.size.w - boxWidth) / 2, g.size.h - theme.border - boxHeight
    return {
        key = "player", edge = "bottom", spring = theme.softBounce,
        pip = { edge = "bottom", x = x + boxWidth - 96, y = y, before = 200, after = 200, topic = "music",
            exit = { opacity = 0, dy = boxHeight, animate = theme.leave } },
        rect = { x = x, y = y, w = boxWidth, h = boxHeight },
        part = kit.canvas({ w = boxWidth, h = boxHeight }, {
            -- Needs the permission for System Audio Recording.
            { { node = ui.shader({ source = "spectrum.metal", audio = true, w = boxWidth - 2 * theme.radius, h = boxHeight - 20,
                opacity = 0.28, decorative = true }),
                w = boxWidth - 2 * theme.radius, h = boxHeight - 20 }, theme.radius, 20 },
            { music.cover(ctx, 178, 16), 24, (boxHeight - 178) / 2 },
            { texts, 226, (boxHeight - texts.h) / 2 },
        }),
    }
end
