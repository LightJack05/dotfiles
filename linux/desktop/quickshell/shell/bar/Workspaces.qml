import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.components
import qs.config

Row {
    id: root

    required property ShellScreen screen
    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(screen)

    spacing: 2

    Repeater {
        model: ScriptModel {
            values: Hyprland.workspaces.values.filter(w => w.monitor === root.monitor && !w.name.startsWith("special:"))
        }

        Item {
            id: entry

            required property HyprlandWorkspace modelData
            readonly property bool active: modelData.active

            width: label.implicitWidth + (active ? 28 : 18)
            height: root.height

            Behavior on width {
                NumberAnimation { duration: Theme.openDuration; easing.type: Easing.OutBack; easing.overshoot: 2 }
            }

            Rectangle {
                anchors.fill: parent
                anchors.topMargin: 4
                anchors.bottomMargin: 4
                radius: Theme.radiusSmall
                color: entry.active ? Theme.accent : entry.modelData.urgent ? Theme.red : hover.hovered ? Theme.hover : "transparent"

                Behavior on color {
                    ColorAnimation { duration: Theme.quick }
                }
            }

            Label {
                id: label
                anchors.centerIn: parent
                text: entry.modelData.name
                color: entry.active || entry.modelData.urgent ? Theme.accentText : Theme.text
            }

            HoverHandler {
                id: hover
            }

            TapHandler {
                onTapped: entry.modelData.activate()
            }
        }
    }
}
