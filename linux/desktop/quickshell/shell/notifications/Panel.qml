import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.UPower
import Quickshell.Wayland
import qs.components
import qs.config
import qs.services

// Slides in from the right: quick settings above the notifications.
PanelWindow {
    id: window

    readonly property bool open: Notifs.panelOpen
    readonly property bool covered: Monitors.covered(screen)
    readonly property int topEdge: covered || !Visibility.shown ? 0 : Theme.barHeight
    readonly property int base: covered || !Visibility.shown ? 0 : Theme.border
    readonly property int boxWidth: 390

    readonly property real depth: reveal.value

    onOpenChanged: {
        if (open) {
            if (!visible)
                screen = Quickshell.screens.find(s => s.name === Monitors.focused) ?? Quickshell.screens[0];
            keys.forceActiveFocus();
        }
    }

    Reveal {
        id: reveal
        target: window.open ? window.boxWidth : 0
    }

    visible: open || depth > 0
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "quickshell"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    MouseArea {
        id: keys
        anchors.fill: parent
        focus: true
        onClicked: Notifs.panelOpen = false
        Keys.onEscapePressed: Notifs.panelOpen = false
    }

    CornerBump {
        anchors.fill: parent
        screen: window.screen
        topEdge: window.topEdge
        base: window.base
        boxWidth: window.depth
        full: true
    }

    Item {
        id: box

        x: parent.width - window.base - window.depth
        y: window.topEdge
        width: window.boxWidth
        height: parent.height - window.topEdge - window.base

        // Clicks on the panel don't close it.
        MouseArea {
            anchors.fill: parent
        }

        Grid {
            id: tiles

            readonly property real tileWidth: (width - spacing) / 2

            x: Theme.padding
            y: Theme.padding
            width: parent.width - 2 * Theme.padding
            columns: 2
            spacing: 8

            Tile {
                readonly property WifiDevice device: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null

                visible: device !== null
                width: tiles.tileWidth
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
                width: tiles.tileWidth
                icon: active ? 0xf00af : 0xf00b2
                title: "Bluetooth"
                subtitle: !active ? "Off" : connected.length > 1 ? `${connected.length} devices` : connected[0]?.name ?? "Not connected"
                active: adapter?.enabled ?? false
                onClicked: adapter.enabled = !adapter.enabled
            }
            Tile {
                width: tiles.tileWidth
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

                width: tiles.tileWidth
                icon: current === PowerProfile.PowerSaver ? 0xf032a : current === PowerProfile.Performance ? 0xf14de : 0xf05d1
                title: "Power mode"
                subtitle: current === PowerProfile.PowerSaver ? "Power saver" : current === PowerProfile.Performance ? "Performance" : "Balanced"
                active: current !== PowerProfile.Balanced
                tint: current === PowerProfile.PowerSaver ? Theme.green : Theme.orange
                onClicked: PowerProfiles.profile = profiles[(profiles.indexOf(current) + 1) % profiles.length]
            }
            Tile {
                width: tiles.tileWidth
                icon: 0xf147d
                title: "Music wave"
                subtitle: Players.wave ? "Without windows" : "Off"
                active: Players.wave
                tint: Theme.teal
                onClicked: Players.wave = !Players.wave
            }
            Tile {
                visible: Wallpapers.available
                width: tiles.tileWidth
                icon: 0xf0e09
                title: "Next wallpaper"
                subtitle: Wallpapers.title
                onClicked: Wallpapers.next()
            }
        }

        Header {
            id: header
            anchors.top: tiles.bottom
            anchors.topMargin: 16
            x: Theme.padding
            width: tiles.width
            text: "Notifications"

            IconButton {
                visible: Notifs.all.length > 0
                code: 0xf05e9
                onClicked: Notifs.clear()
            }
        }

        ListView {
            id: list

            anchors.top: header.bottom
            anchors.topMargin: 8
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Theme.padding
            x: Theme.padding
            width: tiles.width
            clip: true
            spacing: 8
            boundsBehavior: Flickable.StopAtBounds

            model: ScriptModel {
                values: window.visible ? Notifs.all : []
            }

            delegate: Card {
                required property var modelData

                width: ListView.view.width
                notif: modelData
                // The list misses height changes during its transitions.
                onHeightChanged: Qt.callLater(list.forceLayout)
                bodyLines: 6
            }

            remove: Transition {
                NumberAnimation { property: "x"; to: 120; duration: Theme.closeDuration; easing.type: Easing.OutCubic }
                NumberAnimation { property: "opacity"; to: 0; duration: Theme.closeDuration }
            }
            displaced: Transition {
                NumberAnimation { property: "y"; duration: Theme.openDuration; easing.type: Easing.OutBack; easing.overshoot: Theme.overshoot }
            }
        }

        Column {
            visible: Notifs.all.length === 0
            anchors.centerIn: list
            spacing: 8

            Icon {
                anchors.horizontalCenter: parent.horizontalCenter
                code: 0xf009c
                font.pixelSize: 34
                color: Theme.textDim
            }
            Label {
                text: "Nothing new"
                color: Theme.textDim
            }
        }
    }
}
