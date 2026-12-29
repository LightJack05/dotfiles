import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.UPower
import qs.components
import qs.config
import qs.frame
import qs.services

Item {
    id: root

    required property ShellScreen screen
    required property QsWindow window
    required property PopoutState popouts

    Workspaces {
        anchors.left: parent.left
        anchors.leftMargin: Theme.border
        height: parent.height
        screen: root.screen
        popouts: root.popouts
    }

    ModeIndicator {
        id: mode
        anchors.centerIn: parent
    }

    Row {
        id: right
        anchors.right: parent.right
        anchors.rightMargin: Theme.border
        height: parent.height

        Tray {
            height: parent.height
            window: root.window
        }

        Module {
            id: music

            // Room for the title between the mode and the other modules.
            readonly property real room: {
                let others = 0;
                for (const module of right.children) {
                    if (module !== music && module.visible)
                        others += module.width;
                }
                return (root.width - mode.width) / 2 - others - 70;
            }

            visible: Players.visible
            popouts: root.popouts
            popout: "Music"
            tint: Players.tint

            Icon { height: parent.height; code: Players.playing ? 0xf075a : 0xf03e4; color: Players.tint }
            Label {
                height: parent.height
                visible: music.room > 40
                width: Math.min(implicitWidth, 180, music.room)
                elide: Text.ElideRight
                text: Players.player?.trackTitle ?? ""
            }
        }

        Module {
            visible: Audio.available
            popouts: root.popouts
            popout: "Sound"
            onRightClicked: Audio.toggleMute()
            onScrolled: steps => Audio.change(steps * 0.05)

            Icon {
                height: parent.height
                code: Audio.icon
                color: Audio.muted ? Theme.red : Theme.text
            }
            Label { height: parent.height; text: `${Math.round(Audio.volume * 100)}%` }
        }

        Module {
            id: network

            readonly property var devices: Networking.devices.values.filter(d => d.connected)
            readonly property bool wired: devices.some(d => d.type === DeviceType.Wired)
            readonly property var wifi: devices.find(d => d.type === DeviceType.Wifi)?.networks.values.find(n => n.connected) ?? null

            popouts: root.popouts
            popout: "Networks"

            Icon {
                height: parent.height
                visible: Flight.active
                code: 0xf001d
                color: Theme.orange
            }
            Icon {
                height: parent.height
                // The plane says it already.
                visible: !Flight.active || network.wired || Networking.wifiEnabled
                code: {
                    if (network.wired)
                        return 0xf0200;
                    if (!network.wifi)
                        return 0xf05aa;
                    return [0xf091f, 0xf0922, 0xf0925, 0xf0928][Math.min(3, Math.floor(network.wifi.signalStrength * 4))];
                }
                color: network.wired || network.wifi ? Theme.text : Theme.textDim
            }
            Icon {
                height: parent.height
                visible: Vpn.active
                font.pixelSize: 14
                code: 0xf099d
                color: Theme.green
            }
        }

        Module {
            id: bluetooth

            readonly property int connected: Bluetooth.devices.values.filter(d => d.connected).length
            readonly property bool on: Bluetooth.defaultAdapter?.enabled ?? false

            visible: Bluetooth.defaultAdapter !== null
            popouts: root.popouts
            popout: "BluetoothDevices"

            Icon {
                height: parent.height
                code: !bluetooth.on ? 0xf00b2 : bluetooth.connected > 0 ? 0xf00b1 : 0xf00af
                color: !bluetooth.on ? Theme.textDim : bluetooth.connected > 0 ? Theme.accent : Theme.text
            }
            Label { height: parent.height; visible: bluetooth.connected > 0; text: bluetooth.connected }
        }

        Module {
            visible: Brightness.available
            popouts: root.popouts
            popout: "Backlight"
            onScrolled: steps => Brightness.change(steps * 0.05)

            Icon { height: parent.height; code: AutoBrightness.active ? 0xf00e1 : Brightness.icon }
            Label { height: parent.height; text: `${Math.round(Brightness.value * 100)}%` }
        }

        Module {
            id: power

            readonly property UPowerDevice battery: UPower.displayDevice
            readonly property real level: battery.percentage
            readonly property bool plugged: !UPower.onBattery
            readonly property color tint: plugged ? Theme.green : level <= 0.1 ? Theme.red : level <= 0.15 ? Theme.orange : Theme.text

            popouts: root.popouts
            popout: "Power"

            Icon {
                height: parent.height
                visible: power.battery.isLaptopBattery
                // battery_10 to battery_90 are consecutive.
                code: power.plugged ? 0xf0084 : power.level >= 0.95 ? 0xf0079 : 0xf007a + Math.max(0, Math.min(8, Math.floor(power.level * 10) - 1))
                color: power.tint
            }
            Label {
                height: parent.height
                visible: power.battery.isLaptopBattery
                text: `${Math.round(power.level * 100)}%`
                color: power.tint
            }
            Icon {
                height: parent.height
                font.pixelSize: 14
                code: PowerProfiles.profile === PowerProfile.PowerSaver ? 0xf032a : PowerProfiles.profile === PowerProfile.Performance ? 0xf14de : 0xf05d1
                color: Theme.textDim
            }
        }

        Module {
            popouts: root.popouts
            popout: "Calendar"

            SystemClock {
                id: clock
                precision: SystemClock.Seconds
            }

            Label { height: parent.height; text: Qt.formatDateTime(clock.date, "yyyy-MM-dd"); color: Theme.textDim }
            RollingText { height: parent.height; text: Qt.formatDateTime(clock.date, "HH:mm") }
            Label { height: parent.height; text: Qt.formatDateTime(clock.date, ":ss"); leftPadding: -6 }
        }

        Module {
            onClicked: Notifs.togglePanel()
            onRightClicked: Notifs.dnd = !Notifs.dnd

            Icon {
                height: parent.height
                code: Notifs.dnd ? 0xf009b : Notifs.unread > 0 ? 0xf009a : 0xf009c
                color: Notifs.dnd ? Theme.purple : Notifs.unread > 0 ? Theme.accent : Theme.text
                // Hangs from its top
                transformOrigin: Item.Top

                SequentialAnimation on rotation {
                    id: ring
                    running: false
                    NumberAnimation { to: 24; duration: 90; easing.type: Easing.OutQuad }
                    NumberAnimation { to: -20; duration: 150; easing.type: Easing.InOutQuad }
                    NumberAnimation { to: 13; duration: 140; easing.type: Easing.InOutQuad }
                    NumberAnimation { to: -8; duration: 130; easing.type: Easing.InOutQuad }
                    NumberAnimation { to: 0; duration: 130; easing.type: Easing.InOutQuad }
                }
                Connections {
                    target: Notifs

                    function onArrived(): void {
                        if (Life.playful)
                            ring.restart();
                    }
                }
            }
            Label {
                height: parent.height
                visible: Notifs.unread > 0
                text: Notifs.unread
                color: Notifs.dnd ? Theme.purple : Theme.accent
            }
        }
    }
}
