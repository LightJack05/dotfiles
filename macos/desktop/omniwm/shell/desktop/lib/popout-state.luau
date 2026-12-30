--!strict
-- Decides which popout of one screen is open, like frame/PopoutState.qml.
-- Hovering opens after a short delay, leaving closes after a grace period,
-- clicking pins.

local popouts = {}

-- Moving between modules switches faster than the first opening.
local openDelay, switchDelay, closeDelay = 0.13, 0.07, 0.26

local function later(state: any, seconds: number, run: () -> ())
    state.popTimer = (state.popTimer or 0) + 1
    local timer = state.popTimer
    omniwm.after(seconds, function()
        if state.popTimer == timer then
            run()
        end
    end)
end

local function cancel(state: any)
    state.popTimer = (state.popTimer or 0) + 1
end

function popouts.key(name: string, arg: string?): string
    return if arg then `{name}:{arg}` else name
end

-- The open popout, or nothing: { name, arg, key, pinned }
function popouts.current(ctx: any): any
    return ctx.state.pop
end

function popouts.close(ctx: any)
    cancel(ctx.state)
    ctx.state.pop = nil
    ctx.state.popHovered = false
end

local function show(state: any, target: any, pinned: boolean)
    if not state.pop or state.pop.key ~= target.key then
        -- Starts at today again.
        state.calendarOffset = 0
    end
    state.pop = { name = target.name, arg = target.arg, key = target.key, pinned = pinned }
end

local function update(ctx: any)
    local state = ctx.state
    cancel(state)
    local pop, hovered = state.pop, state.popTarget
    if pop and pop.pinned then
        return
    end
    if hovered then
        if not pop or pop.key ~= hovered.key then
            later(state, if pop then switchDelay else openDelay, function()
                if state.popTarget then
                    show(state, state.popTarget, false)
                end
            end)
        end
    elseif pop and not state.popHovered then
        later(state, closeDelay, function()
            popouts.close(ctx)
        end)
    end
end

-- The pointer enters or leaves a module of the bar.
function popouts.hover(ctx: any, name: string?, arg: string?, inside: boolean)
    local key = if name then popouts.key(name, arg) else nil
    local state = ctx.state
    if inside then
        state.popTarget = if name then { name = name, arg = arg, key = key } else nil
    elseif state.popTarget and state.popTarget.key == key then
        state.popTarget = nil
    end
    update(ctx)
end

-- The pointer enters or leaves the popout itself.
function popouts.inside(ctx: any, inside: boolean)
    ctx.state.popHovered = inside
    update(ctx)
end

function popouts.toggle(ctx: any, name: string, arg: string?)
    local state = ctx.state
    local key = popouts.key(name, arg)
    cancel(state)
    if state.pop and state.pop.pinned and state.pop.key == key then
        popouts.close(ctx)
    else
        show(state, { name = name, arg = arg, key = key }, true)
    end
end

return table.freeze(popouts)
