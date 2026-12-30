--!strict
local kit = require("../kit")
local network = require("../network")
local theme = require("../theme")

local width = 310
local rowHeight = 44

return function(ctx: any): kit.Part
    local wifi = ctx.data.wifi
    local state = network.state(ctx)
    local parts = {
        kit.header(ctx, width, "Network", {
            kit.iconButton({ code = 0xf0493, help = "Wi-Fi settings", onClick = "wifi settings" }),
            -- macOS leaves the switch itself to its settings.
            if wifi then kit.toggle("wifi", wifi.power, "wifi settings") else nil,
        } :: any),
    }
    if state.wired then
        parts[#parts + 1] = kit.entry(ctx, width, {
            key = "wired", icon = 0xf0200, title = "Wired",
            subtitle = ctx.data.connection and ctx.data.connection.interface or "", active = true,
        })
    end
    if wifi and wifi.power and wifi.location ~= "authorized" then
        parts[#parts + 1] = kit.entry(ctx, width, {
            key = "location", icon = 0xf034e, title = "Show the networks", subtitle = "Their names need the location",
            iconColor = theme.yellow, onClick = "wifi authorize",
        })
    elseif wifi and wifi.power then
        local networks = ctx.data.wifiNetworks
        local rows = {}
        local function add(entry: any)
            local connected = wifi.connected and wifi.ssid == entry.ssid
            local joining = networks.joining == entry.id
            rows[#rows + 1] = kit.entry(ctx, width, {
                key = "network-" .. entry.id, icon = network.icon(entry.rssi), title = entry.ssid,
                subtitle = if joining then "Connecting…" elseif connected then "Connected" elseif entry.known then "Saved" else "",
                badge = if entry.secured then 0xf033e else nil, active = connected,
                onClick = if connected then nil else "wifi join " .. entry.id,
            })
        end
        if networks then
            for _, entry in networks.known do add(entry) end
            for _, entry in networks.other do add(entry) end
            if networks.failure then
                parts[#parts + 1] = kit.label(ctx, networks.failure.message, { w = width, color = theme.red })
            end
        end
        if #rows > 0 then
            local list = kit.column(width, 6, rows)
            -- Half a row more than fits shows that the list goes on.
            local height = math.min(list.h, 6.5 * rowHeight)
            parts[#parts + 1] = {
                node = ui.column({ key = "networks", w = width, h = height, scroll = true, center = false, list.node }),
                w = width, h = height,
            }
        else
            parts[#parts + 1] = kit.label(ctx, "Looking for networks…", { w = width, h = 30, color = theme.textDim, align = "center" })
        end
    end
    return kit.column(width, 6, parts)
end
