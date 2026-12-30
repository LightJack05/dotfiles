--!strict
-- The special workspaces behind the Apple logo, then the others, like
-- bar/Workspaces.qml.

local kit = require("../kit")
local popouts = require("../popout-state")
local specials = require("../specials")
local theme = require("../theme")

local workspaces = {}

local gap = 2

-- Without the empty ones, like in Hyprland, where those don't exist
function workspaces.shown(ctx: any): { any }
    local list = {}
    for _, workspace in ctx.data.bar.workspaces do
        if workspace.focused or #workspace.windows > 0 then
            list[#list + 1] = workspace
        end
    end
    return list
end

-- The workspace this screen shows. Only one of all screens has the focus.
local function active(ctx: any): string?
    local navigation = ctx.data.island.navigation
    return if navigation then navigation.workspace else nil
end

function workspaces.go(ctx: any, workspace: any)
    local front = specials.front(ctx)
    if front then
        -- It would stay in front. Without the focus, the first toggle only gives
        -- it back.
        local pad = specials.pad(ctx, front.slot)
        for _ = 1, if pad and pad.focused then 1 else 2 do
            omniwm.run(`scratchpad toggle {front.slot}`)
        end
    end
    omniwm.run(`switch-workspace anywhere {workspace.id}`)
end

-- Elements for the bar and where the popouts hang from
function workspaces.draw(ctx: any, height: number, slots: { [string]: number }, room: number): { any }
    local items = {}
    local front = specials.front(ctx)
    local pill = height - 8
    local open = popouts.current(ctx)
    local current = active(ctx)

    -- The logo, or the name of the special workspace in front
    local title = if front then kit.label(ctx, front.title, { color = theme.accentText }) else nil
    local logoWidth = if title then title.w + 24 else 36
    local x = theme.border
    slots.specials = x + logoWidth / 2
    local highlight = if front then { x = x, w = logoWidth } else nil

    items[1] = ui.stack(kit.at({
        key = "logo", w = logoWidth, h = height, animate = theme.leave, cursor = "pointer",
        pressScale = 0.9, pressAnimate = theme.bounce,
        onHover = function(next, event) popouts.hover(next, "specials", nil, event.phase == "began") end,
        onClick = function(next) popouts.toggle(next, "specials") end,
        ui.box({
            w = logoWidth, h = pill, radius = theme.radiusSmall, animate = theme.quick,
            fill = if not front and open and open.key == "specials" then theme.hover else 0,
            hover = if front then nil else theme.hover,
        }),
        if title then title.node else kit.icon(0xf0035, { size = 17, color = theme.accent }).node,
    }, x, 0))
    x += logoWidth + gap

    local list = workspaces.shown(ctx)
    -- Without room for all names, only the active one keeps its name.
    local needed = x
    for _, workspace in list do
        needed += ctx.format.measure(workspace.name, { font = theme.font, size = theme.fontSize, weight = "semibold" }) + 24 + gap
    end
    local short = needed > room
    for _, workspace in list do
        local isActive = workspace.id == current or (current == nil and workspace.focused)
        local lit = isActive and not front
        local name = if short and not isActive then string.match(workspace.name, "^(%d+):") or workspace.name else workspace.name
        local label = kit.label(ctx, name, { color = if lit then theme.accentText else theme.text })
        local width = label.w + 24
        if x + width > room then
            break
        end
        local key = popouts.key("workspace", workspace.id)
        slots[key] = x + width / 2
        if lit then
            highlight = { x = x, w = width }
        end
        items[#items + 1] = ui.stack(kit.at({
            key = "workspace-" .. workspace.id, w = width, h = height, animate = theme.morph, cursor = "pointer",
            appear = { opacity = 0, scale = 0.8, animate = theme.bounce }, exit = { opacity = 0, scale = 0.8, animate = theme.leave },
            pressScale = 0.9, pressAnimate = theme.bounce,
            onHover = function(next, event) popouts.hover(next, "workspace", workspace.id, event.phase == "began") end,
            onClick = function(next) workspaces.go(next, workspace) end,
            ui.box({
                w = width, h = pill, radius = theme.radiusSmall, animate = theme.quick,
                fill = if lit then 0 elseif isActive then theme.raised else 0,
                hover = if lit then nil else theme.hover,
            }),
            label.node,
        }, x, 0))
        x += width + gap
    end

    if highlight then
        -- One highlight for all. Its back edge gives way a moment later than its
        -- front edge, so that it stretches over to the next workspace.
        table.insert(items, 1, ui.box(kit.at({
            key = "highlight", w = highlight.w, h = pill, radius = theme.radiusSmall, fill = theme.accent,
            animate = theme.bounce, trail = true,
        }, highlight.x, 4)))
    end
    slots.workspacesEnd = x
    return items
end

return table.freeze(workspaces)
