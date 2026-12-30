-- The launcher and the clipboard history are OmniWM's command palette, in the
-- colors of themes/desktop.luau. This gives it the shape of the shell and the
-- calculator of the Linux launcher.

local calculator = require("./calculator")
local theme = require("./theme")

-- From OmniWM's own style
return require("./skin")({
    commandPalettePanel = function(_, props)
        props.radius = theme.radius + 4
        props.material = "regular"
        props.fill = theme.frame
        props.border = theme.outline
        props.borderWidth = 1
        props.center = false
        return ui.column(props)
    end,
    -- "= 2 * 21" finds nothing, which leaves room for the result.
    commandPaletteEmpty = function(ctx, palette, width)
        local expression = string.match(palette.query, "^%s*=(.*)$")
        if not expression then
            return nil
        end
        local result = calculator.run(expression)
        return ui.row({
            key = "result", w = width, h = 64, pad = 20, radius = theme.radiusSmall, hover = if result then theme.hover else nil,
            cursor = if result then "pointer" else nil,
            onClick = if result then function() omniwm.clipboard.copy(result) end else nil,
            ui.text({ text = result or "…", font = theme.font, size = 26, weight = "semibold", color = theme.text, grow = 1,
                maxWidth = width - 160 }),
            ui.text({ text = if result then "Click to copy" else "", font = theme.font, size = 11, weight = "semibold",
                color = theme.textDim }),
        })
    end,
})
