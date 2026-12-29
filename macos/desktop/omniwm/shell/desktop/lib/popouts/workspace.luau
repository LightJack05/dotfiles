--!strict
-- The windows of a workspace. Clicking one goes to it. OmniWM shows a live
-- preview of the window under the pointer.
local kit = require("../kit")
local popouts = require("../popout-state")
local theme = require("../theme")
local workspaces = require("../bar/workspaces")

local width = 280

return function(ctx: any, id: string?): kit.Part
    local workspace
    for _, candidate in ctx.data.bar.workspaces do
        if candidate.id == id then
            workspace = candidate
        end
    end
    if not workspace then
        return kit.label(ctx, "No windows", { w = width, h = 40, align = "center", color = theme.textDim })
    end
    local parts = {}
    local count = 0
    for _, item in workspace.windows do
        for _, window in item.windows do
            count += 1
            if count <= 8 then
                parts[#parts + 1] = kit.entry(ctx, width, {
                    key = "window-" .. window.id, h = 42, active = window.focused,
                    image = ui.icon({ app = item.bundle, placeholder = "app", w = 18, h = 18 }),
                    title = if window.title ~= "" then window.title else item.name, subtitle = item.name,
                    target = window.id, preview = true,
                    onClick = function(next)
                        popouts.close(next)
                        omniwm.run("window navigate " .. window.id)
                    end,
                })
            end
        end
    end
    if count == 0 then
        parts[1] = kit.entry(ctx, width, {
            key = "empty", icon = 0xf0328, title = "No windows", subtitle = workspace.name,
            onClick = function(next) workspaces.go(next, workspace) end,
        })
    else
        parts[#parts + 1] = kit.label(ctx, `{count} {if count == 1 then "window" else "windows"}`, {
            w = width, h = 16, size = 11, align = "center", color = theme.textDim,
        })
    end
    return kit.column(width, 6, parts)
end
