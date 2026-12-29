--!strict
local network = {}

local bars = { 0xf091f, 0xf0922, 0xf0925, 0xf0928 }

-- Signal strength from 0 to 3
function network.level(rssi: number?): number
    if not rssi then
        return 0
    end
    return if rssi >= -55 then 3 elseif rssi >= -67 then 2 elseif rssi >= -78 then 1 else 0
end

function network.icon(rssi: number?): number
    return bars[network.level(rssi) + 1]
end

function network.state(ctx: any): { icon: number, connected: boolean, wired: boolean, name: string }
    local connection, wifi = ctx.data.connection, ctx.data.wifi
    if connection and connection.kind == "ethernet" then
        return { icon = 0xf0200, connected = true, wired = true, name = "Wired" }
    end
    if wifi and wifi.connected then
        -- The name needs the permission for the location.
        return { icon = network.icon(wifi.rssi), connected = true, wired = false, name = wifi.ssid or "Connected" }
    end
    return { icon = 0xf05aa, connected = false, wired = false, name = if wifi and not wifi.power then "Off" else "Not connected" }
end

return table.freeze(network)
