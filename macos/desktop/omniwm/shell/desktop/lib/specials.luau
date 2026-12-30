--!strict
-- The special workspaces of Hyprland. Here they are scratchpads: OmniWM shows
-- their windows above any workspace. Keep in sync with specials in OmniWM's
-- init.luau, which knows what to start in them.

local specials = {}

specials.list = table.freeze({
    { slot = 1, name = "magic", key = "S", title = "Magic", icon = 0xf0068 },
    { slot = 2, name = "music", key = "M", title = "Music", icon = 0xf075a },
    { slot = 3, name = "btop", key = "B", title = "Btop", icon = 0xf0a07 },
    { slot = 4, name = "intelligence", key = "I", title = "Intelligence", icon = 0xf09d1 },
})

-- The scratchpad in a slot, if it has windows
function specials.pad(ctx: any, slot: number): any
    for _, pad in ctx.data.bar.scratchpads do
        if pad.id == slot then
            return pad
        end
    end
    return nil
end

-- The one in front, or nothing
function specials.front(ctx: any): any
    for _, special in specials.list do
        local pad = specials.pad(ctx, special.slot)
        if pad and pad.visible then
            return special
        end
    end
    return nil
end

-- Only one with windows. Starting its program is up to its keys in init.luau.
function specials.toggle(slot: number)
    omniwm.run(`scratchpad toggle {slot}`)
end

return table.freeze(specials)
