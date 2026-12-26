import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Mpris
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
    }

    ModeIndicator {
        anchors.centerIn: parent
    }

    Row {
        anchors.right: parent.right
        anchors.rightMargin: Theme.border
        height: parent.height

        Tray {
            height: parent.height
            window: root.window
        }

        Module {
            id: music

            readonly property MprisPlayer player: Mpris.players.values.find(p => p.isPlaying) ?? null

            visible: player !== null
            onClicked: player?.togglePlaying()

            Icon { height: parent.height; code: 0xf075a; color: Theme.purple }
            Label {
                height: parent.height
                width: Math.min(implicitWidth, 180)
                elide: Text.ElideRight
                text: music.player?.trackTitle ?? ""
            }
        }

        Module {
            visible: Audio.available
            onClicked: Apps.run("pavucontrol")
            onScrolled: steps => Audio.change(steps * 0.05)

            Icon {
                height: parent.height
                code: Audio.muted ? 0xf0581 : Audio.volume > 0.6 ? 0xf057e : Audio.volume > 0.2 ? 0xf0580 : 0xf057f
                color: Audio.muted ? Theme.red : Theme.text
            }
            Label { height: parent.height; text: `${Math.round(Audio.volume * 100)}%` }
        }

        Module {
            id: network

            readonly property var devices: Networking.devices.values.filter(d => d.connected)
            readonly property bool wired: devices.some(d => d.type === DeviceType.Wired)
            readonly property var wifi: devices.find(d => d.type === DeviceType.Wifi)?.networks.values.find(n => n.connected) ?? null

            Icon {
                height: parent.height
                code: {
                    if (network.wired)
                        return 0xf0200;
                    if (!network.wifi)
                        return 0xf05aa;
                    return [0xf091f, 0xf0922, 0xf0925, 0xf0928][Math.min(3, Math.floor(network.wifi.signalStrength * 4))];
                }
                color: network.wired || network.wifi ? Theme.text : Theme.textDim
            }
        }

        Module {
            readonly property int connected: Bluetooth.devices.values.filter(d => d.connected).length
            readonly property bool on: Bluetooth.defaultAdapter?.enabled ?? false

            visible: Bluetooth.defaultAdapter !== null
            onClicked: Apps.run("blueman-manager")

            Icon {
                height: parent.height
                code: !parent.parent.on ? 0xf00b2 : parent.parent.connected > 0 ? 0xf00b1 : 0xf00af
                color: !parent.parent.on ? Theme.textDim : parent.parent.connected > 0 ? Theme.accent : Theme.text
            }
            Label { height: parent.height; visible: parent.parent.connected > 0; text: parent.parent.connected }
        }

        Module {
            visible: Brightness.available
            onScrolled: steps => Brightness.change(steps * 0.05)

            Icon { height: parent.height; code: Brightness.value > 0.6 ? 0xf00e0 : Brightness.value > 0.25 ? 0xf00df : 0xf00de }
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
            Label { height: parent.height; text: Qt.formatDateTime(clock.date, "HH:mm:ss") }
        }

        Module {
            // Until the shell has its own notification panel.
            onClicked: Apps.run("swaync-client -t")

            Icon { height: parent.height; code: 0xf009c }
        }
    }
}
