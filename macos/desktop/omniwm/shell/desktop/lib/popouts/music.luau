--!strict
local kit = require("../kit")
local music = require("../music")
local theme = require("../theme")

return function(ctx: any): kit.Part
    local media = ctx.data.media
    local width = 220
    local passed, total = music.times(ctx)
    local buttons = music.buttons(ctx, 28)
    local dim = { size = 11, color = theme.textDim, h = 34 }
    local ends = kit.label(ctx, total, dim)
    local texts = kit.column(width, 4, {
        kit.label(ctx, if media and media.title ~= "" then media.title else "Unknown title", { size = 15, w = width }),
        kit.label(ctx, if media then (if media.artist ~= "" then media.artist else media.app) else "",
            { w = width, color = theme.textDim }),
        music.seekBar(ctx, width, 5),
        kit.canvas({ w = width, h = 34 }, {
            { kit.label(ctx, passed, dim), 0, 0 },
            { buttons, (width - buttons.w) / 2, 0 },
            { ends, width - ends.w, 0 },
        }),
    })
    return kit.row(14, { music.cover(ctx, 116, theme.radius), texts })
end
