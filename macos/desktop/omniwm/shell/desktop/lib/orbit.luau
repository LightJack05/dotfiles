--!strict
-- The processor as a planet and its cores as moons, like mission/Orbit.qml: the
-- more one has to do, the faster it flies and the hotter it glows. On Linux this
-- runs with every frame. Here the script gives each moon its next place four
-- times a second, and OmniWM moves it there.

local kit = require("./kit")
local theme = require("./theme")

local orbit = {}

local planet, flat, step = 66, 0.34, 0.25
local glide = { duration = step, curve = "linear" }

local function rings(count: number): number
    return math.max(1, math.ceil(count / 8))
end

local function advance(ctx: any)
    local state = ctx.state.orbit
    local cores = if ctx.data.cpuDetail then ctx.data.cpuDetail.cores else {}
    local count = rings(#cores)
    for index, percent in cores do
        local ring = (index - 1) % count
        local speed = state.speeds[index] or 0
        speed += (percent / 100 - speed) * 0.55
        local phase = state.phases[index] or 2 * math.pi * ((index - 1) // count) / math.ceil(#cores / count) + ring * 0.5
        -- The inner ones are faster, as it should be.
        state.phases[index] = phase + step * (0.16 + 1.7 * speed) * (1.25 - 0.25 * ring)
        state.speeds[index] = speed
    end
end

function orbit.start(ctx: any)
    ctx.state.orbit = { turn = ((if ctx.state.orbit then ctx.state.orbit.turn else 0) + 1), phases = {}, speeds = {} }
    local turn = ctx.state.orbit.turn
    local function tick()
        omniwm.after(step, function()
            if ctx.state.orbit.turn == turn and ctx.data.vars.mode == "mission-control" then
                advance(ctx)
                tick()
            end
        end)
    end
    advance(ctx)
    tick()
end

-- A circle as a path, from its left end
local function circle(x: number, y: number, r: number): string
    return string.format("M %.1f %.1f a %.1f %.1f 0 1 0 %.1f 0 a %.1f %.1f 0 1 0 %.1f 0", x, y, r, r, 2 * r, r, r, -2 * r)
end

-- Scattered, but always the same
local sky: { string } = {}
local function stars(w: number, h: number): { string }
    if #sky > 0 then
        return sky
    end
    for group = 0, 4 do
        local d = {}
        for index = group, 79, 5 do
            local a, b = math.sin(index * 127.1) * 43758.5453 % 1, math.sin(index * 311.7) * 24634.6345 % 1
            local r = (1 + index % 3 * 0.6) / 2
            d[#d + 1] = circle(8 + a * (w - 16), 8 + b * (h - 16), r)
        end
        sky[group + 1] = table.concat(d, " ")
    end
    return sky
end

-- The colors of the planet from its lit side to its dark one
local discs = 28
local shaded, shades = "", {} :: { string }
local function shade(color: string): { string }
    if shaded ~= color then
        local light, dark = theme.lighter(color, 1.35), theme.lighter(color, 1 / 3.2)
        for index = 1, discs do
            local t = index / discs
            shades[index] = if t < 0.45 then theme.mix(light, color, t / 0.45) else theme.mix(color, dark, (t - 0.45) / 0.55)
        end
        shaded = color
    end
    return shades
end

function orbit.draw(ctx: any, w: number, h: number): kit.Part
    local load = (ctx.data.cpu or 0) / 100
    local cores = if ctx.data.cpuDetail then ctx.data.cpuDetail.cores else {}
    local state = ctx.state.orbit or { phases = {}, speeds = {} }
    local count = rings(#cores)
    local cx, cy = w / 2, h / 2
    local function reach(ring: number): number
        return planet + 50 + (w / 2 - planet - 74) * (if count == 1 then 0.5 else ring / (count - 1))
    end

    -- Seen at an angle: half of the rings and moons are behind the planet.
    local tilted: { [any]: any } = kit.at({ key = "tilted", w = w, h = h, rotate = -14 }, 0, 0)
    local function halves(name: string, sweep: number)
        local d = {}
        for ring = 0, count - 1 do
            local r = reach(ring)
            d[ring + 1] = string.format("M %.1f %.1f A %.1f %.1f 0 0 %d %.1f %.1f", cx - r, cy, r, r * flat, sweep, cx + r, cy)
        end
        tilted[#tilted + 1] = ui.path(kit.at({ key = name, w = w, h = h, border = theme.outline, borderWidth = 1.2, fill = 0,
            d = table.concat(d, " ") }, 0, 0))
    end
    local function moons(near: boolean)
        for index = 1, #cores do
            local phase, speed = state.phases[index], state.speeds[index]
            if not phase or (math.sin(phase) >= 0) ~= near then
                continue
            end
            local close = math.sin(phase)
            local r = reach((index - 1) % count)
            local size = (7 + 8 * speed) * (1 + 0.28 * close)
            local glow = size * (2 + speed)
            tilted[#tilted + 1] = ui.stack(kit.at({
                key = "moon-" .. index, w = 40, h = 40, opacity = 0.72 + 0.28 * close, animate = glide,
                ui.box({ key = "glow", w = glow, h = glow, radius = glow / 2, fill = theme.alpha(theme.heat(speed), 0.12 + 0.2 * speed),
                    animate = glide }),
                ui.box({ key = "moon", w = size, h = size, radius = size / 2, fill = theme.lighter(theme.heat(speed), 1.15),
                    animate = glide }),
            }, cx + r * math.cos(phase) - 20, cy + r * flat * close - 20))
        end
    end

    local color = theme.heat(load)
    halves("far", 1)
    moons(false)
    tilted[#tilted + 1] = ui.box(kit.at({ key = "halo", w = 2 * planet + 34, h = 2 * planet + 34, radius = planet + 17,
        fill = theme.alpha(color, 0.14), animate = 0.5 },
        cx - planet - 17, cy - planet - 17))
    -- Lit from the upper left. OmniWM has no gradients, so these are discs.
    local globe: { [any]: any } = kit.at({ key = "planet", w = 2 * planet, h = 2 * planet }, cx - planet, cy - planet)
    globe[1] = ui.path(kit.at({ w = 2 * planet, h = 2 * planet, mask = true, fill = "#ffffff", d = circle(0, planet, planet) }, 0, 0))
    local colors = shade(color)
    for index = discs, 1, -1 do
        local r = index / discs * planet * 1.5
        globe[#globe + 1] = ui.box(kit.at({ key = "disc" .. index, w = 2 * r, h = 2 * r, radius = r, fill = colors[index],
            animate = 0.5 }, planet - 22 - r, planet - 26 - r))
    end
    tilted[#tilted + 1] = ui.stack(globe :: any)
    halves("near", 0)
    moons(true)

    local items: { [any]: any } = { key = "orbit", w = w, h = h }
    for index, d in stars(w, h) do
        items[index] = ui.path(kit.at({ key = "stars" .. index, w = w, h = h, fill = theme.alpha(theme.text, 0.05 + index * 0.07),
            d = d }, 0, 0))
    end
    items[#items + 1] = ui.stack(tilted :: any)
    items[#items + 1] = kit.column(120, 0, {
        kit.label(ctx, `{math.round(100 * load)}%`, { w = 120, size = 32, weight = "bold", align = "center", color = "#ffffff" }),
        kit.label(ctx, "CPU", { w = 120, size = 11, align = "center", color = "#ffffffbf" }),
    }).node
    return { node = ui.stack(items :: any), w = w, h = h }
end

return table.freeze(orbit)
