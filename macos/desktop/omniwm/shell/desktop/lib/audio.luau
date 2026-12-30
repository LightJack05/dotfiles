--!strict
-- Icons for the sound, the same as on Linux
local audio = {}

function audio.icon(volume: number, muted: boolean?): number
    if muted then
        return 0xf0581
    end
    return if volume > 60 then 0xf057e elseif volume > 20 then 0xf0580 else 0xf057f
end

function audio.set(value: number)
    omniwm.run(`volume set {math.round(value * 100)}`)
end

function audio.change(data: any, by: number)
    omniwm.run(`volume set {math.clamp(math.round((data.volume or 0) + by), 0, 100)}`)
end

function audio.brightnessIcon(value: number): number
    return if value > 60 then 0xf00e0 elseif value > 25 then 0xf00df else 0xf00de
end

function audio.setBrightness(value: number)
    omniwm.run(`brightness set {math.round(value * 100)}`)
end

-- For the output devices
function audio.device(kind: string): number
    return if string.find(kind, "airpods") or kind == "headphones" or kind == "beats" then 0xf02cb
        elseif kind == "display" or kind == "airplay" then 0xf0379
        else 0xf04c3
end

return table.freeze(audio)
