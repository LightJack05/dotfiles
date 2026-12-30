--!strict
local audio = require("../audio")
local kit = require("../kit")
local theme = require("../theme")

local width = 300

return function(ctx: any): kit.Part
    local data = ctx.data
    local parts = {
        kit.header(ctx, width, "Sound", {
            kit.iconButton({ code = 0xf0493, help = "Sound settings", onClick = function()
                omniwm.open("x-apple.systempreferences:com.apple.Sound-Settings.extension")
            end }),
        }),
        kit.section(ctx, width, "Output"),
    }
    local function level(key: string, value: number, muted: boolean?, icon: number, mute: number, change: (number) -> (), command: string)
        return kit.canvas({ w = width, h = 28 }, {
            { kit.slider(width - 80, {
                key = key, value = value / 100, icon = icon, fill = if muted then theme.textDim else nil,
                onChange = function(_, to) change(to) end,
            }), 0, 0 },
            { kit.label(ctx, `{math.round(value)}%`, { w = 40, h = 28, align = "trailing" }), width - 74, 0 },
            { kit.iconButton({ key = key .. "-mute", code = mute, onClick = command }), width - 28, 0 },
        })
    end
    if data.volume then
        parts[#parts + 1] = level("volume", data.volume, data.muted, audio.icon(data.volume, data.muted),
            if data.muted then 0xf0581 else 0xf057e, audio.set, "volume mute")
    end
    for _, output in data.outputs or {} do
        parts[#parts + 1] = kit.entry(ctx, width, {
            key = "output-" .. output.id, icon = audio.device(output.kind), title = output.name, active = output.default,
            onClick = "volume output " .. output.id,
        })
    end
    local microphone = data.microphone
    if microphone and microphone.volume then
        parts[#parts + 1] = kit.section(ctx, width, "Input")
        local code = if microphone.muted then 0xf036d else 0xf036c
        parts[#parts + 1] = level("microphone", microphone.volume, microphone.muted, code, code, function(to)
            omniwm.run(`microphone set {math.round(to * 100)}`)
        end, "microphone mute")
    end
    return kit.column(width, 6, parts)
end
