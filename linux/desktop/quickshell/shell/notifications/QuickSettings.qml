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
        onClicked: Flight.setBluetooth(!adapter.enabled)
    }
    Tile {
        visible: Flight.available
        width: root.tileWidth
        compact: root.compact
        icon: Flight.active ? 0xf001d : 0xf001e
        title: "Flight mode"
        subtitle: {
            if (!Flight.active)
                return "Off";
            const on = [Networking.wifiEnabled ? "Wi-Fi" : "", Bluetooth.defaultAdapter?.enabled ? "Bluetooth" : ""].filter(n => n);
            return on.length ? `${on.join(", ")} on` : "All radios off";
        }
        active: Flight.active
        tint: Theme.orange
        onClicked: Flight.toggle()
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
        // No room for it in Mission Control
        visible: Wallpapers.available && !root.compact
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
        title: "Jelly"
        subtitle: Life.playful ? "Things wobble" : "Off"
        active: Life.playful
        tint: Theme.pink
        onClicked: Life.playful = !Life.playful
    }
    Tile {
        visible: root.playful
        width: root.tileWidth
        compact: root.compact
        icon: Life.pip && Life.clippy ? 0xf03e2 : 0xf02a0
        title: "Pip"
        subtitle: !Life.pip ? "Asleep" : Life.clippy ? "Clippy mode" : "Drops by"
        active: Life.pip
        tint: Theme.yellow
        // Off, dropping by, Clippy mode
        onClicked: {
            if (!Life.pip) {
                Life.wake();
            } else if (!Life.clippy) {
                Life.clippy = true;
                Life.tip();
            } else {
                Life.pip = false;
            }
        }
    }
}
