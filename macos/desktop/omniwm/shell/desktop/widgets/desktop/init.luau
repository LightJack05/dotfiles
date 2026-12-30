--!strict
-- The desktop shell. One root covers each screen and draws all of it: the
-- border, the bar and what grows out of them. The counterpart of
-- linux/desktop/quickshell/shell, see README.md of macos/desktop/omniwm.

local bar = require("../lib/bar/bar")
local emoji = require("../lib/panels/emoji")
local frame = require("../lib/frame")
local life = require("../lib/life")
local orbit = require("../lib/orbit")
local osd = require("../lib/osd")
local pip = require("../lib/pip")
local popouts = require("../lib/popout-state")
local theme = require("../lib/theme")

local contents: { [string]: (any, string?) -> any } = {
    backlight = require("../lib/popouts/backlight"),
    bluetooth = require("../lib/popouts/bluetooth"),
    calendar = require("../lib/popouts/calendar"),
    music = require("../lib/popouts/music"),
    networks = require("../lib/popouts/networks"),
    power = require("../lib/popouts/power"),
    sound = require("../lib/popouts/sound"),
    specials = require("../lib/popouts/specials"),
    workspace = require("../lib/popouts/workspace"),
}

-- The panels are key modes of init.luau, which open with their keys and close
-- with Escape. OmniWM tells which one is on.
local panels: { [string]: (any, any) -> any } = {
    emoji = emoji.surface,
    ["mission-control"] = require("../lib/panels/mission"),
    notifications = require("../lib/panels/notifications"),
    player = require("../lib/panels/player"),
}

-- What an open popout or panel shows anyway
local shows: { [string]: { [string]: boolean } } = {
    sound = { volume = true }, backlight = { brightness = true }, music = { track = true },
    player = { volume = true, track = true }, ["mission-control"] = { volume = true, brightness = true },
}

local function popout(ctx: any, g: any, slots: { [string]: number }): any
    local pop = popouts.current(ctx)
    local center = pop and slots[pop.key]
    if not pop or not center then
        return nil
    end
    local part = contents[pop.name](ctx, pop.arg)
    local w, h = part.w + 2 * theme.padding, part.h + 2 * theme.padding
    return {
        key = "popout", content = pop.key, edge = "top", part = part,
        rect = { x = frame.hang(g, center, w), y = g.bar, w = w, h = h },
        onHover = function(next, event) popouts.inside(next, event.phase == "began") end,
        onOutside = function(next) popouts.close(next) end,
    }
end

function render(ctx: any)
    local g = frame.geometry(ctx)
    local strip, slots = bar.draw(ctx, g)
    local surfaces = {}
    local open = popout(ctx, g, slots)
    if open then
        surfaces[#surfaces + 1] = open
    end
    local vars = ctx.data.vars
    local panel = if vars.display == g.display then panels[vars.mode or ""] else nil
    local place: pip.Place? = nil
    if panel then
        local surface = panel(ctx, g)
        place = surface.pip
        surface.onOutside = function()
            omniwm.run("exit-keyboard-mode")
        end
        surfaces[#surfaces + 1] = surface
    end
    local pop = popouts.current(ctx)
    local message = osd.surface(ctx, g, (if panel then shows[vars.mode] else shows[if pop then pop.name else ""]) or {})
    if message then
        surfaces[#surfaces + 1] = message
    end
    local guest = pip.place(ctx, g, if panel then vars.mode else nil, place)
    local tree: { [any]: any } = { w = g.size.w, h = g.size.h, frame.glass(g, surfaces, if guest then pip.foot(ctx, guest) else nil), strip }
    local lights = life.draw(ctx, g)
    if lights then
        tree[#tree + 1] = lights
    end
    for _, door in if panel then {} else pip.doors(ctx, g) do
        tree[#tree + 1] = door
    end
    for _, surface in surfaces do
        tree[#tree + 1] = frame.content(surface)
    end
    if guest then
        tree[#tree + 1] = pip.draw(ctx, g, guest)
    end
    return ui.stack(tree :: any)
end

local function start(ctx: any)
    local settings = ctx.data.settings or {}
    local state = ctx.state
    for _, name in { "playful", "pip" } do
        -- The tiles in the notification panel win over shell.luau.
        local saved = omniwm.store.get(name)
        state[name] = if saved ~= nil then saved else settings[name] ~= false
    end
    pip.wait(ctx)
    life.start(ctx)
end

-- Values are "<display> <what>", as every screen gets the event.
function trigger(ctx: any, event: any)
    if event.source == "host" then
        if event.name == "reloaded" then
            start(ctx)
        end
        return
    end
    local display, value = string.match(event.value or "", "^(%S+)%s*(.*)$")
    if display ~= ctx.data.bar.monitorId or not value then
        return
    end
    if event.name == "key" then
        osd.key(ctx, value)
    elseif event.name == "emoji-open" then
        emoji.open(ctx)
    elseif event.name == "emoji-move" then
        local dx, dy = string.match(value, "^(%S+) (%S+)$")
        emoji.move(ctx, tonumber(dx) or 0, tonumber(dy) or 0)
    elseif event.name == "session" and (value == "lock" or value == "logout") then
        omniwm.run("session " .. value)
    elseif event.name == "panel" then
        pip.host(ctx, value)
        if value == "mission-control" then
            orbit.start(ctx)
        end
    elseif event.name == "pip" then
        pip.visit(ctx, value)
    end
end
