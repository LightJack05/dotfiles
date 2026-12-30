--!strict
-- Which panel is open on this screen. With the keys it is a key mode of init.luau,
-- so that Escape and the keys of the player work. The shell can't start a mode or
-- run anything else from init.luau: OmniWM only lets widgets in its own bar do
-- that. So a panel opened with the mouse is just remembered here.

local openPanel = {}

local panels = { emoji = true, ["mission-control"] = true, notifications = true, player = true }

function openPanel.name(ctx: any): string?
    local vars = ctx.data.vars
    if vars.mode and panels[vars.mode] then
        return if vars.display == ctx.data.bar.monitorId then vars.mode else nil
    end
    return ctx.state.panel
end

function openPanel.close(ctx: any)
    if ctx.state.panel then
        ctx.state.panel = nil
    else
        omniwm.run("exit-keyboard-mode")
    end
end

return table.freeze(openPanel)
