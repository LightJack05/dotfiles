--!strict
-- What is on the bar, like bar/Bar.qml: workspaces, the mode and the modules.

local audio = require("../audio")
local kit = require("../kit")
local music = require("../music")
local network = require("../network")
local openPanel = require("../open-panel")
local pip = require("../pip/pip")
local popouts = require("../popout-state")
local theme = require("../theme")
local workspaces = require("./workspaces")

local bar = {}

type Module = {
    name: string,
    parts: { kit.Part },
    popout: string?,
    tint: string?,
    onClick: ((any) -> ())?,
    onRightClick: (string | ((any) -> ()))?,
    -- One notch of the mouse wheel is 1; trackpads send fractions.
    onScroll: ((any, number) -> ())?,
}

local modeColors: { [string]: string } = {
    normal = theme.accent, resize = theme.green, move = theme.teal, workspace = theme.pink, config = theme.orange,
}
-- Modes that belong to a panel of the shell, not to the windows
local panelModes = { player = true, ["mission-control"] = true, notifications = true, emoji = true }

local function digits(ctx: any, height: number, text: string): kit.Part
    -- Letters roll upwards when they change, like the drum of a counter.
    local parts = {}
    for index = 1, #text do
        local letter = string.sub(text, index, index)
        local label = kit.label(ctx, letter, { h = height })
        parts[index] = {
            node = ui.stack({
                key = "digit-" .. index, w = label.w, h = height,
                ui.stack({
                    key = letter, w = label.w, h = height,
                    appear = { opacity = 0, dy = height * 0.7, animate = theme.softBounce },
                    exit = { opacity = 0, dy = -height * 0.7, animate = theme.softBounce },
                    label.node,
                }),
            }),
            w = label.w, h = height,
        }
    end
    return kit.row(0, parts, height)
end

local function toggleNotifications(ctx: any)
    if openPanel.name(ctx) == "notifications" then
        openPanel.close(ctx)
    else
        ctx.state.panel = "notifications"
        pip.host(ctx, "notifications")
    end
end

-- With little room, first the date goes (1) and then the percentages (2).
local function modules(ctx: any, height: number, room: number, tight: number): { Module }
    local data = ctx.data
    local list: { Module } = {}
    local function icon(code: number, color: string?, size: number?): kit.Part
        return kit.icon(code, { color = color, size = size, h = height })
    end
    local function label(text: string, style: any?): kit.Part
        local s = style or {}
        s.h = height
        return kit.label(ctx, text, s)
    end

    -- Icons of other apps that OmniWM's Hidden Bar took from the menu bar
    local tray = {}
    for index, item in data.hiddenBar.items do
        if index > 12 then
            break
        end
        tray[index] = {
            node = ui.stack({
                key = "tray-" .. item.id, w = 26, h = height - 8, radius = theme.radiusSmall, hover = theme.hover,
                help = item.name, cursor = "pointer",
                onClick = "hidden-bar activate " .. item.id, onRightClick = "hidden-bar activate " .. item.id,
                if item.image then ui.image({ image = item.image, w = math.min(20, item.w), h = math.min(18, item.h) })
                    else ui.symbol({ name = "app.dashed", w = 16, h = 16, color = theme.text }),
            }),
            w = 26, h = height - 8,
        }
    end
    if #tray > 0 then
        list[#list + 1] = { name = "tray", parts = { kit.row(2, tray, height) } }
    end

    local playing = data.media
    if playing and playing.title ~= "" then
        local parts = { icon(if playing.playing then 0xf075a else 0xf03e4, music.tint) }
        if room > 40 then
            local width = ctx.format.measure(playing.title, { font = theme.font, size = theme.fontSize, weight = "semibold" })
            parts[2] = label(playing.title, { w = math.ceil(math.min(width, 180, room)) })
        end
        list[#list + 1] = { name = "music", popout = "music", parts = parts, tint = music.tint }
    end

    if data.volume then
        list[#list + 1] = {
            name = "sound", popout = "sound",
            parts = {
                icon(audio.icon(data.volume, data.muted), if data.muted then theme.red else nil),
                if tight < 2 then label(`{math.round(data.volume)}%`) else nil,
            } :: any,
            onRightClick = function() omniwm.run("volume mute") end,
            onScroll = function(next, steps) audio.change(next.data, steps * 5) end,
        }
    end

    local link = network.state(ctx)
    list[#list + 1] = {
        name = "networks", popout = "networks",
        parts = { icon(link.icon, if link.connected then nil else theme.textDim) },
    }

    local bluetooth = data.bluetooth
    if bluetooth then
        local connected = 0
        for _, device in bluetooth.devices do
            if device.connected then
                connected += 1
            end
        end
        local parts = { icon(if not bluetooth.power then 0xf00b2 elseif connected > 0 then 0xf00b1 else 0xf00af,
            if not bluetooth.power then theme.textDim elseif connected > 0 then theme.accent else nil) }
        if connected > 0 then
            parts[2] = label(tostring(connected))
        end
        list[#list + 1] = { name = "bluetooth", popout = "bluetooth", parts = parts }
    end

    local brightness = data.brightness
    if brightness and brightness.available then
        list[#list + 1] = {
            name = "backlight", popout = "backlight",
            parts = { icon(audio.brightnessIcon(brightness.value)),
                if tight < 2 then label(`{math.round(brightness.value)}%`) else nil } :: any,
            onScroll = function(next: any, steps: number)
                local now = next.data.brightness
                audio.setBrightness(math.clamp((if now then now.value else 0) / 100 + steps * 0.05, 0, 1))
            end,
        }
    end

    local level, power = data.battery, data.power
    if level then
        local plugged = power ~= nil and power.source == "ac"
        local tint = if plugged then theme.green elseif level <= 10 then theme.red elseif level <= 15 then theme.orange else theme.text
        -- battery_10 to battery_90 are consecutive.
        local code = if plugged then 0xf0084 elseif level >= 95 then 0xf0079
            else 0xf007a + math.clamp(math.floor(level / 10) - 1, 0, 8)
        list[#list + 1] = {
            name = "power", popout = "power",
            parts = {
                icon(code, tint), label(`{math.round(level)}%`, { color = tint }),
                icon(if power and power.lowPower then 0xf032a else 0xf05d1, theme.textDim, 14),
            },
        }
    end

    local date, time
    if power and power.lowPower and data.clock then
        -- Seconds wake the shell sixty times a minute; even os.time and os.date
        -- count as asking for them. These two change once a minute.
        date, time = data.date, { digits(ctx, height, data.clock) }
    else
        local now = kit.now(ctx)
        date = os.date("!%Y-%m-%d", now) :: string
        time = { digits(ctx, height, os.date("!%H:%M", now) :: string), label(os.date("!:%S", now) :: string) }
    end
    list[#list + 1] = {
        name = "calendar", popout = "calendar",
        parts = { if tight < 1 then label(date, { color = theme.textDim }) else kit.space(0, height), kit.row(0, time, height) },
    }

    local notifications = data.notifications
    local count = if notifications then #notifications.items else 0
    -- Rings when there is one more.
    local state = ctx.state
    if state.unread and count > state.unread then
        state.rings = (state.rings or 0) + 1
    end
    state.unread = count
    local bell = { kit.icon(if count > 0 then 0xf009a else 0xf009c, {
        color = if count > 0 then theme.accent else nil, h = height,
        pulse = if not state.rings or not state.playful then nil else {
            key = "bell-" .. state.rings, duration = 0.64, rotate = { 0, 14, 24, 8, -14, -20, -6, 9, 13, 3, -6, -8, -3, 0 },
        },
    }) }
    if count > 0 then
        bell[2] = label(tostring(count), { color = theme.accent })
    end
    list[#list + 1] = { name = "notifications", parts = bell, onClick = toggleNotifications,
        onRightClick = "focus settings" }
    return list
end

local function drawModule(ctx: any, m: Module, x: number, width: number, height: number)
    local hops = ctx.state.hops or {}
    local open = popouts.current(ctx)
    local row = kit.row(6, m.parts, height)
    local pill = height - 8
    local scroll, click, right, popout = m.onScroll, m.onClick, m.onRightClick, m.popout
    return ui.stack(kit.at({
        key = "module-" .. m.name, w = width, h = height, animate = theme.morph,
        cursor = if m.name ~= "tray" then "pointer" else nil,
        onHover = if m.name == "tray" then nil else function(next: any, event: any)
            local inside = event.phase == "began"
            if inside and next.state.playful then
                local all: any = next.state.hops or {}
                all[m.name] = (all[m.name] or 0) + 1
                next.state.hops = all
            end
            popouts.hover(next, popout, nil, inside)
        end,
        onClick = if popout or click then function(next)
            if popout then
                popouts.toggle(next, popout)
            end
            if click then
                click(next)
            end
        end else nil,
        onRightClick = right,
        onScroll = if scroll then function(next, event) scroll(next, kit.steps(event)) end else nil,
        pressScale = if m.name ~= "tray" then 0.9 else nil, pressAnimate = if m.name ~= "tray" then theme.bounce else nil,
        ui.box({
            w = width, h = pill, radius = theme.radiusSmall, animate = theme.quick,
            fill = if open and open.key == popout and popout then theme.hover elseif m.tint then theme.alpha(m.tint, 0.2) else 0,
            hover = if m.name ~= "tray" then theme.hover else nil,
        }),
        ui.stack({ w = row.w, h = row.h, pulse = if hops[m.name] then kit.hop("hop-" .. hops[m.name], 3) else nil, row.node }),
    }, x, 0))
end

-- The elements of the bar, and the middle of every module, for the popouts
function bar.draw(ctx: any, g: any): (any, { [string]: number })
    local slots: { [string]: number } = {}
    local height = g.bar
    local children: { [any]: any } = kit.at({ key = "bar", w = g.size.w, h = height }, 0, 0)
    local mode = ctx.data.vars.mode or "normal"
    local shownMode = if panelModes[mode] then "normal" else mode
    local modeLabel = kit.label(ctx, string.upper((string.gsub(shownMode, "%-", "/"))), {
        h = height, color = modeColors[string.split(shownMode, "-")[1]] or theme.yellow,
    })
    -- In the middle, or left of the notch, as the modules need the other side
    local modeX = if g.notch then g.notch.x - modeLabel.w - 16 else (g.size.w - modeLabel.w) / 2
    local middleEnd = if g.notch then g.notch.x + g.notch.w else modeX + modeLabel.w

    -- First without the title of the track, to see what room there is for it.
    local function widths(list: { Module }): (number, { number })
        local total, each = 0, {}
        for index, m in list do
            each[index] = kit.row(6, m.parts, height).w + (if m.name == "tray" then 4 else 18)
            total += each[index]
        end
        return total, each
    end
    local bare: { Module }, used, tight = {}, math.huge, -1
    while used > g.size.w - theme.border - middleEnd - 8 and tight < 2 do
        tight += 1
        bare = modules(ctx, height, 0, tight)
        used = widths(bare)
    end
    local room = g.size.w - theme.border - used - middleEnd - 30
    local list = if room > 40 and ctx.data.media then modules(ctx, height, room, tight) else bare
    local total, each = widths(list)
    local x = g.size.w - theme.border - total
    for index, m in list do
        children[#children + 1] = drawModule(ctx, m, x, each[index], height)
        slots[m.popout or m.name] = x + each[index] / 2
        x += each[index]
    end

    for _, item in workspaces.draw(ctx, height, slots, modeX - 10) do
        children[#children + 1] = item
    end
    children[#children + 1] = ui.stack(kit.at({
        key = "mode", w = modeLabel.w, h = height,
        ui.stack({ key = shownMode, w = modeLabel.w, h = height, appear = { opacity = 0, scale = 0.8, animate = theme.bounce },
            exit = { opacity = 0, animate = theme.quick }, modeLabel.node }),
    }, modeX, 0))
    return ui.stack(children :: any), slots
end

return table.freeze(bar)
