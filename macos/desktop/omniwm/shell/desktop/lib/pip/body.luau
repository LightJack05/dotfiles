--!strict
-- How Pip looks, standing upright, like life/PipBody.qml and PipFace.qml. Every
-- part has a key and a spring, and OmniWM moves it when its place changes.

local behavior = require("./behavior")
local kit = require("../kit")
local music = require("../music")
local theme = require("../theme")

local body = {}

local ink = "#1a1d2e"
-- The frame as it looks on a dark window
local dusk = "#191b26"
local tints = { love = "#f0a3d6", sleepy = "#9d95e8", dizzy = "#a6d6a0" }
-- The stage Pip stands on, where the edge is in it, and how far Pip stands out
body.width, body.height, body.sill = 150, 112, 100
local stageWidth, stageHeight, sill, depth = body.width, body.height, body.sill, 50
local appear = { response = 0.3, bounce = 0.42 }
local rubber = { response = 0.34, bounce = 0.72 }
local lookTime = 0.16

-- Hops to the music, two a second. OmniWM plays all four by itself.
local function dance(count: number): any
    local samples = {}
    for index = 0, 79 do
        local t = index % 20 / 20 * 0.5
        samples[index + 1] = if t < 0.16 then -5 * (1 - (1 - t / 0.16) ^ 2) elseif t < 0.32 then -5 * (1 - ((t - 0.16) / 0.16) ^ 2) else 0
    end
    return { key = "dance-" .. count, duration = 2, dy = samples }
end

local function face(pip: any, now: string, tint: string): any
    local arched = now == "happy" or now == "love"
    local wide = now == "surprised"
    local talking = pip.line ~= nil and pip.letters < pip.length
    local parts: { [any]: any } = kit.at({
        key = "face", w = 66, h = depth, animate = lookTime,
    }, (stageWidth - 66) / 2 + pip.lookX * 5, 0)
    for _, side in { -1, 1 } do
        local left = 33 + side * 14 - 6
        local curve = if arched then "M 1 10 Q 6 1 11 10" elseif now == "sleepy" then "M 1 8 Q 6 13 11 8"
            elseif now == "dizzy" then "M 2 4 L 10 12 M 10 4 L 2 12" else nil
        if curve then
            parts[#parts + 1] = ui.path(kit.at({ key = `curve{side}`, w = 12, h = 15, border = ink, borderWidth = 2.6, fill = 0,
                d = curve }, left, 15))
        else
            local w, h = if wide then 14 else 12, math.max(2, (if wide then 18 else 15) * pip.lids)
            parts[#parts + 1] = ui.stack(kit.at({
                key = `eye{side}`, w = w, h = h, radius = w / 2, fill = ink, animate = 0.07,
                -- Two sparks, which move with the eyes
                ui.box(kit.at({ key = "spark", w = 5, h = 5, radius = 2.5, fill = "#ffffff", opacity = pip.lids, animate = lookTime },
                    2 + pip.lookX, 2.5 + pip.lookY)),
                ui.box(kit.at({ key = "glint", w = 2.5, h = 2.5, radius = 1.25, fill = "#ffffffcc", opacity = pip.lids,
                    animate = lookTime },
                    w - 5 + pip.lookX, h - 6 + pip.lookY)),
            }, left + 6 - w / 2, 22.5 - h / 2))
        end
        parts[#parts + 1] = ui.box(kit.at({ key = `cheek{side}`, w = 10, h = 5.5, radius = 2.75, fill = theme.pink,
            opacity = if arched then 0.85 else 0.5, animate = theme.quick }, left + (if side < 0 then -7 else 9), 30))
    end
    if talking or wide or pip.cookie then
        local w, h = 8, if pip.gape then 8 else 3
        if wide and not talking then
            w, h = 6, 7
        end
        parts[#parts + 1] = ui.box(kit.at({ key = "mouth", w = w, h = h, radius = math.min(3.5, h / 2), fill = "#5c2342",
            animate = 0.08 }, 33 - w / 2, 28))
    else
        parts[#parts + 1] = ui.path(kit.at({ key = "smile", w = 12, h = 6, border = ink, borderWidth = 2, fill = 0,
            d = if now == "dizzy" then "M 1 3 Q 3.5 0 6 3 Q 8.5 6 11 3" else "M 1 1 Q 3.5 6 6 1.5 Q 8.5 6 11 1" }, 27, 27))
    end
    if pip.cookie then
        parts[#parts + 1] = ui.stack(kit.at({ key = "cookie", w = 24, h = 24, scale = pip.cookie / 3, animate = 0.06,
            kit.icon(0xf0198, { size = 19, w = 24, h = 24, color = "#e0a868" }).node }, 21, 23))
    end
    return ui.stack(parts :: any)
end

-- All of Pip, standing upright
function body.draw(ctx: any, pip: any, now: string): any
    local tint = (tints :: any)[now] or "#86a8ff"
    local squash = if pip.squash then 0.3 else 0
    local half = 33 * (1 + squash * 0.7)
    local crown = sill - depth * (1 - squash)
    local motion: any = if pip.squash then 0.08 else rubber
    local middle = stageWidth / 2
    local top = theme.lighter(tint, 1.1)
    local perk = if pip.hover or now == "surprised" then 1 elseif now == "sleepy" or now == "dizzy" then -1 else 0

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
    figure[#figure + 1] = ui.box(kit.at({ key = "head", w = 2 * half, h = sill - fade - crown, radius = 25, fill = top,
        animate = motion }, middle - half, crown))
    local from, steps = crown + 18, 6
    local each = (sill - fade - from) / steps
    for index = 1, steps do
        figure[#figure + 1] = ui.box(kit.at({ key = "belly" .. index, w = 2 * half, h = each + 1,
            fill = theme.mix(top, tint, index / steps), animate = motion }, middle - half, from + (index - 1) * each))
    end
    for index = 1, fade do
        figure[#figure + 1] = ui.box(kit.at({ key = "foot" .. index, w = 2 * half, h = fade + 12 - index,
            fill = theme.mix(tint, dusk, (index - 0.5) / fade), animate = motion },
            middle - half, sill - fade + index - 1))
    end
    figure[#figure + 1] = ui.stack(kit.at({ key = "head-front", w = stageWidth, h = depth, animate = motion, face(pip, now, tint) }, 0,
        crown + pip.lookY * 3.5))
    if behavior.playing(ctx) then
        local x = half + 1
        figure[#figure + 1] = ui.path(kit.at({
            key = "band", w = stageWidth, h = 40, border = "#262a3b", borderWidth = 4, fill = 0, animate = motion,
            d = `M {middle - x} 33 C {middle - x} 0 {middle + x} 0 {middle + x} 33`,
        }, 0, crown - 9))
        for _, side in { -1, 1 } do
            figure[#figure + 1] = ui.box(kit.at({
                key = `cup{side}`, w = 10, h = 19, radius = 5, fill = music.tint, border = "#262a3b", borderWidth = 2, animate = motion,
            }, middle + side * x - 5, crown + 16))
        end
    end
    if pip.dance and behavior.playing(ctx) and not pip.line then
        figure.pulse = dance(pip.dance)
    end

    local rise = if pip.leaving then -0.6 else pip.rise
    local delay = if pip.host then 0.33 else 0
    local stage: { [any]: any } = kit.at({ key = "stage", w = stageWidth, h = stageHeight }, 0, 0)
    -- Nothing shows below the edge it comes out of.
    stage[1] = ui.path({ align = "topLeading", w = stageWidth, h = stageHeight, mask = true, fill = "#ffffff",
        d = `M 0 0 H {stageWidth} V {sill} H 0 Z` })
    stage[2] = ui.stack(kit.at({
        key = "rise", w = stageWidth, h = stageHeight, animate = if pip.leaving then theme.leave else appear,
        appear = { dy = 60, delay = delay, animate = appear },
        ui.stack(figure :: any),
    }, 0, depth * (1 - rise)))
    local whole: { [any]: any } = { ui.stack(stage :: any) }
    -- Paws holding on to the edge
    for _, side in { -1, 1 } do
        local h = if pip.leaving then 0 else 10
        whole[#whole + 1] = ui.box(kit.at({
            key = `paw{side}`, w = 15, h = h, radius = 5, fill = theme.lighter(tint, 1.14), animate = theme.leave,
            appear = { opacity = 0, dy = 5, delay = delay + 0.1, animate = theme.bounce },
        }, middle + side * 19 - 7.5, sill - 0.7 * h))
    end
    return whole
end

return table.freeze(body)
