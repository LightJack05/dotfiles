import QtQuick
import Quickshell.Services.UPower
import qs.components
import qs.config

Column {
    id: root

    readonly property UPowerDevice battery: UPower.displayDevice
    readonly property bool charging: battery.state === UPowerDeviceState.Charging

    function duration(seconds: real): string {
        const minutes = Math.round(seconds / 60);
        const hours = Math.floor(minutes / 60);
        return hours > 0 ? `${hours} h ${minutes % 60} min` : `${minutes} min`;
    }

    // Time and charge above the profiles
    property bool headline: true

    width: 250
    spacing: 6

    Label {
        visible: root.headline && root.battery.isLaptopBattery
        x: 4
        text: {
            const seconds = root.charging ? root.battery.timeToFull : root.battery.timeToEmpty;
            if (seconds > 0)
                return root.duration(seconds) + (root.charging ? " until full" : " remaining");
            return root.battery.state === UPowerDeviceState.FullyCharged ? "Fully charged" : "On AC power";
        }
        font.pixelSize: 15
    }

    Label {
        visible: root.headline && root.battery.isLaptopBattery
        x: 4
        bottomPadding: 6
        text: `${Math.round(root.battery.percentage * 100)}%  ·  ${Math.abs(root.battery.changeRate).toFixed(1)} W`
        color: Theme.textDim
        font.pixelSize: 12
    }

    Repeater {
        model: [
            { profile: PowerProfile.PowerSaver, name: "Power saver", icon: 0xf032a, color: Theme.green },
            { profile: PowerProfile.Balanced, name: "Balanced", icon: 0xf05d1, color: Theme.accent },
            { profile: PowerProfile.Performance, name: "Performance", icon: 0xf14de, color: Theme.orange }
        ]

        Rectangle {
            id: entry

            required property var modelData
            readonly property bool active: PowerProfiles.profile === modelData.profile

            visible: modelData.profile !== PowerProfile.Performance || PowerProfiles.hasPerformanceProfile
            width: root.width
            height: 38
            radius: Theme.radiusSmall
            color: active ? modelData.color : hover.hovered ? Theme.hover : Theme.raised

            Behavior on color {
                ColorAnimation { duration: Theme.quick }
            }

            Icon {
                x: 12
                anchors.verticalCenter: parent.verticalCenter
                code: entry.modelData.icon
                color: entry.active ? Theme.accentText : entry.modelData.color
            }

            Label {
                x: 40
                anchors.verticalCenter: parent.verticalCenter
                text: entry.modelData.name
                color: entry.active ? Theme.accentText : Theme.text
            }

            HoverHandler {
                id: hover
                cursorShape: Qt.PointingHandCursor
            }

            TapHandler {
                onTapped: PowerProfiles.profile = entry.modelData.profile
            }
        }
    }
}
