--!strict
-- What can be switched on and off in the shell. The defaults are in shell.luau;
-- a switch wins over them and survives a restart. Read them from ctx.state.

local saved = {}

local names = { "playful", "pip", "announce" }

function saved.load(ctx: any)
    local defaults = ctx.data.settings or {}
    for _, name in names do
        local value = omniwm.store.get(name)
        ctx.state[name] = if value ~= nil then value else defaults[name] ~= false
    end
end

function saved.toggle(ctx: any, name: string)
    ctx.state[name] = not ctx.state[name]
    omniwm.store.set(name, ctx.state[name])
end

return table.freeze(saved)
