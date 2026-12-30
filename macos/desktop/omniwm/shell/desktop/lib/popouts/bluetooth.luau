--!strict
local kit = require("../kit")
local theme = require("../theme")

local width = 280
local icons: { [string]: number } = {
    headphones = 0xf02cb, keyboard = 0xf030c, mouse = 0xf037d, gamepad = 0xf0297, phone = 0xf011c, computer = 0xf0322,
}

return function(ctx: any): kit.Part
    local bluetooth = ctx.data.bluetooth
    local parts = {
        kit.header(ctx, width, "Bluetooth", { kit.toggle("bluetooth", bluetooth ~= nil and bluetooth.power, "bluetooth settings") }),
    }
    if not bluetooth or bluetooth.access ~= "granted" then
        parts[2] = kit.entry(ctx, width, {
            key = "authorize", icon = 0xf00af, iconColor = theme.yellow, title = "Show the devices",
            subtitle = "Needs the permission for Bluetooth", onClick = "bluetooth authorize",
        })
        return kit.column(width, 6, parts)
    end
    if bluetooth.power then
        local devices = table.clone(bluetooth.devices)
        table.sort(devices, function(a: any, b: any): boolean
            return if a.connected ~= b.connected then a.connected else a.name < b.name
        end)
        for index, device in devices do
            if index > 10 then
                break
            end
            local charge = device.battery or device.left
            parts[#parts + 1] = kit.entry(ctx, width, {
                key = "device-" .. device.id, icon = icons[device.kind] or 0xf00af, title = device.name,
                subtitle = if not device.connected then "" elseif charge then `Connected  ·  {math.round(charge)}%` else "Connected",
                active = device.connected,
                -- Only works as a plain command, not from a function.
                onClick = (if device.connected then "bluetooth disconnect " else "bluetooth connect ") .. device.id,
            })
        end
        parts[#parts + 1] = kit.entry(ctx, width, { key = "pair", icon = 0xf0415, title = "Pair a new device",
            onClick = "bluetooth settings" })
    end
    return kit.column(width, 6, parts)
end
