--!strict
-- Mission Control: how the machine is doing, what is running, and the quick
-- settings, like mission/MissionControl.qml. Drops from the middle of the bar.

local audio = require("../audio")
local kit = require("../kit")
local quick = require("../quick")
local theme = require("../theme")

local boxWidth, boxHeight = 1200, 752
local span = 60

-- The last minute. Only collected while it is open.
local history = { cpu = {} :: { number }, memory = {} :: { number }, at = 0 }

local function remember(ctx: any)
    local now = ctx.data.seconds
    if now <= history.at then
        return
    end
    -- After a break the old values belong somewhere else.
    if now - history.at > 10 then
        table.clear(history.cpu)
        table.clear(history.memory)
    end
    history.at = now
    for list, value in { [history.cpu] = ctx.data.cpu or 0, [history.memory] = ctx.data.memory or 0 } do
        list[#list + 1] = value / 100
        if #list > span then
            table.remove(list, 1)
        end
    end
end

type Items = { { any } }

local function pod(ctx: any, w: number, h: number, order: number, title: string?, note: string?, items: Items): kit.Part
    if title then
        local heading = kit.label(ctx, title, { h = 16 })
        items[#items + 1] = { heading, 16, 12 }
        items[#items + 1] = { kit.label(ctx, note or "", { size = 11, h = 16, w = w - heading.w - 42, align = "trailing", color = theme.textDim }),
            heading.w + 26, 12 }
    end
    -- They pop in one after the other.
    return kit.canvas({
        key = "pod-" .. order, w = w, h = h, radius = 16, fill = theme.raised,
        appear = { opacity = 0, scale = 0.9, delay = 0.06 + order * 0.045, animate = theme.morph },
    }, items)
end

local function size(ctx: any, bytes: number): string
    return ctx.format.bytes(bytes, "memory")
end

local function processor(ctx: any): kit.Part
    local detail = ctx.data.cpuDetail
    local items: Items = { { kit.graph(268, 96, history.cpu, 1, theme.accent, span), 16, 40 } }
    local cores = if detail then detail.cores else {}
    local step = 268 / math.max(1, #cores)
    for index, busy in cores do
        local load = busy / 100
        items[#items + 1] = { {
            node = ui.stack({
                key = "core-" .. index, w = step - 2, h = 46, radius = 3, fill = theme.raised, help = `Core {index}: {math.round(busy)}%`,
                ui.box({ key = "level", align = "bottom", w = step - 2, h = math.max(3, 46 * load), radius = 3, fill = theme.heat(load), animate = 0.5 }),
            }),
            w = step - 2, h = 46,
        }, 16 + (index - 1) * step + 1, 149 }
    end
    return pod(ctx, 300, 212, 0, "Processor", ctx.data.system and ctx.data.system.host.chip, items)
end

local function memory(ctx: any): kit.Part
    local detail, system = ctx.data.memoryDetail, ctx.data.system
    local used, total = if system then system.memory.used else 0, if system then system.memory.total else 1
    local items: Items = {
        { kit.graph(268, 74, history.memory, 1, theme.purple, span), 16, 40 },
        { kit.gauge(ctx, 268, { key = "used", name = "In use", value = `{math.round(100 * used / total)}%`, level = used / total, tint = theme.purple }), 16, 128 },
    }
    local swap = detail and detail.swap
    if swap and swap.total > 0 then
        items[3] = { kit.gauge(ctx, 268, { key = "swap", name = "Swap", value = if swap.used < 1048576 then "Unused" else size(ctx, swap.used),
            level = swap.used / swap.total, tint = theme.pink }), 16, 164 }
    end
    return pod(ctx, 300, 212, 2, "Memory", `{size(ctx, used)} of {size(ctx, total)}`, items)
end

-- The planet is the processor, and its moons are the cores.
local function space(ctx: any): kit.Part
    local w, h = 502, 438
    local data = ctx.data
    local load = (data.cpu or 0) / 100
    local cx, cy = w / 2, (h - 62) / 2
    local items: Items = {}
    local function ring(key: string, radius: number, seconds: number, from: number, to: number)
        local cores = if data.cpuDetail then data.cpuDetail.cores else {}
        local side = 2 * radius + 16
        local stack: { [any]: any } = { key = key, w = side, h = side, loop = { rotate = { 0, if seconds > 0 then 360 else -360, math.abs(seconds) } } }
        stack[1] = ui.box({ w = 2 * radius, h = 2 * radius, radius = radius, border = theme.outline, borderWidth = 1 })
        local count = math.max(0, math.min(to, #cores) - from + 1)
        for index = from, math.min(to, #cores) do
            local angle = 2 * math.pi * (index - from) / count
            local busy = cores[index] / 100
            local dot = 8 + 8 * busy
            stack[#stack + 1] = ui.box({ key = "core-" .. index, dx = radius * math.cos(angle), dy = radius * math.sin(angle), w = dot, h = dot,
                radius = dot / 2, fill = theme.heat(busy), animate = 0.5 })
        end
        items[#items + 1] = { { node = ui.stack(stack :: any), w = side, h = side }, cx - side / 2, cy - side / 2 }
    end
    ring("inner", 112, 40, 1, 6)
    ring("outer", 156, -64, 7, 24)
    items[#items + 1] = { {
        node = ui.stack({
            key = "planet", w = 140, h = 140, radius = 70, fill = theme.heat(load), animate = 0.5,
            shadow = theme.alpha(theme.heat(load), 0.6), shadowRadius = 30,
            ui.box({ dx = -16, dy = -18, w = 92, h = 92, radius = 46, fill = "#ffffff1a" }),
            kit.column(140, 0, {
                kit.label(ctx, `{math.round(100 * load)}%`, { w = 140, size = 34, weight = "bold", align = "center", color = theme.accentText }),
                kit.label(ctx, "Processor", { w = 140, size = 11, align = "center", color = theme.accentText }),
            }).node,
        }),
        w = 140, h = 140,
    }, cx - 70, cy - 70 }

    local vitals = {}
    local function vital(name: string, value: string?, hot: boolean?)
        if value then
            vitals[#vitals + 1] = { name = name, value = value, hot = hot }
        end
    end
    local thermal, sensors, detail = data.thermal, data.sensors, data.cpuDetail
    vital("Temperature", if thermal and thermal.cpu then `{math.round(thermal.cpu)} °C` else nil, thermal and thermal.cpu and thermal.cpu > 95)
    vital("Graphics", if data.gpu then `{math.round(data.gpu)}%` else nil)
    vital("Power", if sensors and sensors.system then string.format("%.1f W", sensors.system) else nil)
    local fan = sensors and sensors.fans[1]
    vital("Fan", if fan and fan.rpm then (if fan.rpm > 0 then `{math.round(fan.rpm)} rpm` else "Off") else nil)
    vital("Load", if detail and detail.load[1] then string.format("%.2f", detail.load[1]) else nil, detail and detail.load[1] and detail.load[1] > #detail.cores)
    local step = (w - 24) / math.max(1, #vitals)
    for index, v in vitals do
        items[#items + 1] = { kit.column(step, 2, {
            kit.label(ctx, v.value, { w = step, size = 16, align = "center", color = if v.hot then theme.red else theme.text }),
            kit.label(ctx, v.name, { w = step, size = 11, align = "center", color = theme.textDim }),
        }), 12 + (index - 1) * step, h - 56 }
    end
    return pod(ctx, w, h, 1, nil, nil, items)
end

local function controls(ctx: any): kit.Part
    local width = 298
    local parts = {}
    local volume, brightness = ctx.data.volume, ctx.data.brightness
    if volume then
        parts[#parts + 1] = kit.level(ctx, width, { key = "volume", value = volume / 100, icon = audio.icon(volume, ctx.data.muted),
            fill = if ctx.data.muted then theme.textDim else nil, onChange = function(_, to) audio.set(to) end })
    end
    if brightness and brightness.available then
        parts[#parts + 1] = kit.level(ctx, width, { key = "brightness", value = brightness.value / 100, icon = audio.brightnessIcon(brightness.value),
            fill = theme.yellow, onChange = function(_, to) audio.setBrightness(to) end })
    end
    parts[#parts + 1] = quick.tiles(ctx, width, { compact = true })
    return pod(ctx, 330, 318, 3, "Controls", nil, { { kit.column(width, 8, parts), 16, 40 } })
end

local function battery(ctx: any): kit.Part
    local level, power = ctx.data.battery, ctx.data.power
    if not level then
        return pod(ctx, 330, 106, 4, "Power", "Mains", {})
    end
    local charging = power and power.source == "ac"
    local minutes = power and (if charging then power.full else power.remaining)
    local value = if power and power.watts then string.format("%.1f W", math.abs(power.watts)) else ""
    if power and power.cycles then
        value ..= `  ·  {power.cycles} cycles`
    end
    return pod(ctx, 330, 106, 4, "Battery",
        if minutes and minutes > 0 then `{kit.duration(minutes)} {if charging then "until full" else "left"}` elseif charging then "On AC power" else "",
        { { kit.gauge(ctx, 298, { key = "charge", name = `{math.round(level)}%`, value = value, level = level / 100,
            tint = if level > 20 or charging then theme.green else theme.red }), 16, 52 } })
end

local function storage(ctx: any): kit.Part
    local system, speeds = ctx.data.system, ctx.data.network
    local items: Items = {}
    if system then
        items[1] = { kit.gauge(ctx, 268, { key = "disk", name = "Macintosh HD", value = `{size(ctx, system.disk.used)} of {size(ctx, system.disk.total)}`,
            level = system.disk.used / math.max(1, system.disk.total), tint = theme.teal }), 16, 40 }
    end
    local down = if ctx.data.networkHistory then ctx.data.networkHistory.down else {}
    -- At least 100 KB/s, or noise would fill the graph.
    local peak = 100000
    for _, value in down do
        peak = math.max(peak, value)
    end
    items[#items + 1] = { kit.graph(268, 84, down, peak, theme.green, 31), 16, 84 }
    items[#items + 1] = { kit.row(14, {
        kit.label(ctx, `↓ {size(ctx, if speeds then speeds.down else 0)}/s`, { size = 12, color = theme.green }),
        kit.label(ctx, `↑ {size(ctx, if speeds then speeds.up else 0)}/s`, { size = 12, color = theme.textDim }),
    }), 16, 178 }
    return pod(ctx, 300, 212, 5, "Storage and network", nil, items)
end

-- init.luau asks ps for them and leaves them in a variable: name, percent of
-- one core and percent of the memory, with tabs between them.
local function processes(ctx: any): kit.Part
    local items: Items = {}
    local index = 0
    for name, cpu, share in string.gmatch(ctx.data.vars.processes or "", "([^\t\n]+)\t([^\t\n]+)\t([^\n]+)") do
        local column, row = index // 7, index % 7
        if column > 1 then
            break
        end
        local x, y = 16 + column * 415, 40 + row * 23
        local percent = tonumber(cpu) or 0
        items[#items + 1] = { kit.label(ctx, name, { w = 250, h = 20, size = 12 }), x, y }
        items[#items + 1] = { kit.label(ctx, `{share}%`, { w = 60, h = 20, size = 12, align = "trailing", color = theme.textDim }), x + 255, y }
        items[#items + 1] = { kit.label(ctx, `{math.round(percent)}%`, { w = 60, h = 20, size = 12, align = "trailing", color = theme.heat(percent / 100) }), x + 325, y }
        index += 1
    end
    if index == 0 then
        items[1] = { kit.label(ctx, "Measuring…", { size = 12, h = 20, color = theme.textDim }), 16, 40 }
    end
    return pod(ctx, 846, 212, 6, "Processes", "Memory   CPU", items)
end

local function header(ctx: any): Items
    local system, thermal, detail = ctx.data.system, ctx.data.thermal, ctx.data.cpuDetail
    local issues = {}
    if thermal and thermal.cpu and thermal.cpu > 95 then
        issues[#issues + 1] = "Running hot"
    end
    if system and system.memory.pressure and system.memory.pressure ~= "normal" then
        issues[#issues + 1] = "Memory is short"
    end
    if system and system.disk.used > 0.95 * system.disk.total then
        issues[#issues + 1] = "Disk almost full"
    end
    if detail and detail.load[1] and detail.load[1] > 2 * #detail.cores then
        issues[#issues + 1] = "Overloaded"
    end
    local color = if #issues == 0 then theme.green else theme.yellow
    local name = kit.label(ctx, "MISSION CONTROL", { size = 18, weight = "bold", h = 40 })
    local status = kit.label(ctx, if #issues == 0 then "All systems nominal" else table.concat(issues, "  ·  "), { size = 12, h = 26, color = color })
    local uptime = if system then math.floor(system.uptime) else 0
    local days = uptime // 86400
    -- Uptime, like in a launch
    local clock = kit.label(ctx, string.format("T+ %s%02d:%02d:%02d", if days > 0 then days .. "d " else "", uptime // 3600 % 24, uptime // 60 % 60, uptime % 60),
        { size = 18, weight = "bold", h = 40 })
    local time = kit.label(ctx, "Mission time", { size = 12, h = 40, color = theme.textDim })
    return {
        { kit.icon(0xf14de, { size = 24, h = 40, color = theme.accent }), 24, 16 },
        { name, 64, 16 },
        { kit.canvas({ w = status.w + 38, h = 26, radius = 13, fill = theme.alpha(color, 0.16) }, {
            { { node = ui.box({ w = 8, h = 8, radius = 4, fill = color }), w = 8, h = 8 }, 12, 9 }, { status, 28, 0 },
        }), 64 + name.w + 22, 23 },
        { clock, boxWidth - 24 - clock.w, 16 },
        { time, boxWidth - 34 - clock.w - time.w, 16 },
    }
end

return function(ctx: any, g: any): any
    remember(ctx)
    local items = header(ctx)
    for _, item in {
        { processor(ctx), 20, 68 }, { memory(ctx), 20, 294 }, { space(ctx), 334, 68 }, { controls(ctx), 850, 68 },
        { battery(ctx), 850, 400 }, { storage(ctx), 20, 520 }, { processes(ctx), 334, 520 },
    } do
        items[#items + 1] = item
    end
    -- Smaller on small screens
    local shrink = math.min(1, (g.size.w - 40) / boxWidth, (g.inner.h - 30) / boxHeight)
    local w, h = boxWidth * shrink, boxHeight * shrink
    local whole = kit.canvas({ w = boxWidth, h = boxHeight, scale = shrink }, items)
    return {
        key = "mission", edge = "top", spring = theme.softBounce,
        rect = { x = (g.size.w - w) / 2, y = g.bar, w = w, h = h },
        part = { node = ui.stack({ w = w, h = h, whole.node }), w = w, h = h },
    }
end
