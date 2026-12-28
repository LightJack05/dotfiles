import QtQuick
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.UPower
import qs.config
import qs.services

// The quick settings, for the notification panel and Mission Control.
Grid {
    id: root

    readonly property real tileWidth: (width - (columns - 1) * spacing) / columns

    property bool compact: false
    // With the switches for the playful things
    property bool playful: false

    columns: 2
    spacing: 8

    Tile {
        readonly property WifiDevice device: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null

        visible: device !== null
        width: root.tileWidth
        compact: root.compact
        icon: Networking.wifiEnabled ? 0xf05a9 : 0xf05aa
        title: "Wi-Fi"
        subtitle: !Networking.wifiEnabled ? "Off" : device?.networks.values.find(n => n.connected)?.name ?? "Not connected"
        active: Networking.wifiEnabled
        onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
    }
    Tile {
        readonly property BluetoothAdapter adapter: Bluetooth.defaultAdapter
        readonly property var connected: Bluetooth.devices.values.filter(d => d.connected)

        visible: adapter !== null
        width: root.tileWidth
        compact: root.compact
        icon: active ? 0xf00af : 0xf00b2
        title: "Bluetooth"
        subtitle: !active ? "Off" : connected.length > 1 ? `${connected.length} devices` : connected[0]?.name ?? "Not connected"
        active: adapter?.enabled ?? false
        onClicked: adapter.enabled = !adapter.enabled
    }
    Tile {
        width: root.tileWidth
        compact: root.compact
        icon: Notifs.dnd ? 0xf009b : 0xf009a
        title: "Do not disturb"
        subtitle: Notifs.dnd ? "Only critical ones" : "Off"
        active: Notifs.dnd
        tint: Theme.purple
        onClicked: Notifs.dnd = !Notifs.dnd
    }
    Tile {
        readonly property var profiles: [PowerProfile.PowerSaver, PowerProfile.Balanced].concat(PowerProfiles.hasPerformanceProfile ? [PowerProfile.Performance] : [])
        readonly property int current: PowerProfiles.profile

        width: root.tileWidth
        compact: root.compact
        icon: current === PowerProfile.PowerSaver ? 0xf032a : current === PowerProfile.Performance ? 0xf14de : 0xf05d1
        title: "Power mode"
        subtitle: current === PowerProfile.PowerSaver ? "Power saver" : current === PowerProfile.Performance ? "Performance" : "Balanced"
        active: current !== PowerProfile.Balanced
        tint: current === PowerProfile.PowerSaver ? Theme.green : Theme.orange
        onClicked: PowerProfiles.profile = profiles[(profiles.indexOf(current) + 1) % profiles.length]
    }
    Tile {
        width: root.tileWidth
        compact: root.compact
        icon: 0xf147d
        title: "Music wave"
        subtitle: Players.wave ? "Without windows" : "Off"
        active: Players.wave
        tint: Theme.teal
        onClicked: Players.wave = !Players.wave
    }
    Tile {
        visible: Wallpapers.available
        width: root.tileWidth
        compact: root.compact
        icon: 0xf0e09
        title: "Next wallpaper"
        subtitle: Wallpapers.title
        onClicked: Wallpapers.next()
    }
    Tile {
        visible: root.playful
        width: root.tileWidth
        compact: root.compact
        icon: 0xf0674
        title: "Sparkles"
        subtitle: Life.sparkles ? "On" : "Off"
        active: Life.sparkles
        tint: Theme.pink
        onClicked: Life.sparkles = !Life.sparkles
    }
    Tile {
        visible: root.playful
        width: root.tileWidth
        compact: root.compact
        icon: 0xf02a0
        title: "Pip"
        subtitle: Life.pip ? "Lives in the border" : "Asleep"
        active: Life.pip
        tint: Theme.yellow
        onClicked: Life.pip = !Life.pip
    }
}
