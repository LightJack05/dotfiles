import QtQuick
import Quickshell.Bluetooth
import qs.components
import qs.config
import qs.services

Column {
    id: root

    readonly property BluetoothAdapter adapter: Bluetooth.defaultAdapter
    readonly property var devices: Bluetooth.devices.values.filter(d => d.paired).sort((a, b) => b.connected - a.connected || a.name.localeCompare(b.name))

    function iconFor(kind: string): int {
        if (/headset|headphones/.test(kind)) return 0xf02cb;
        if (/audio/.test(kind)) return 0xf04c3;
        if (/keyboard/.test(kind)) return 0xf030c;
        if (/mouse|tablet/.test(kind)) return 0xf037d;
        if (/gaming/.test(kind)) return 0xf0297;
        if (/phone/.test(kind)) return 0xf011c;
        if (/computer/.test(kind)) return 0xf0322;
        return 0xf00af;
    }

    width: 280
    spacing: 6

    Header {
        text: "Bluetooth"
        Toggle {
            checked: root.adapter?.enabled ?? false
            onToggled: root.adapter.enabled = !root.adapter.enabled
        }
    }

    Repeater {
        model: root.adapter?.enabled ? root.devices : []

        Entry {
            required property BluetoothDevice modelData
            icon: root.iconFor(modelData.icon)
            title: modelData.name
            subtitle: {
                switch (modelData.state) {
                case BluetoothDeviceState.Connecting: return "Connecting…";
                case BluetoothDeviceState.Disconnecting: return "Disconnecting…";
                case BluetoothDeviceState.Connected: return modelData.batteryAvailable ? `Connected  ·  ${Math.round(modelData.battery * 100)}%` : "Connected";
                default: return "";
                }
            }
            active: modelData.connected
            onClicked: modelData.connected ? modelData.disconnect() : modelData.connect()
        }
    }

    Entry {
        visible: root.adapter?.enabled ?? false
        icon: 0xf0415
        title: "Pair a new device"
        // Handles PINs, which Quickshell can't.
        onClicked: Apps.run("kitty bluetui")
    }
}
