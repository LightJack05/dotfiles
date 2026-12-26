import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
import qs.components
import qs.config

// The windows of a workspace, as app icons.
Item {
    id: root

    property HyprlandWorkspace payload: null
    readonly property var windows: payload?.toplevels.values ?? []

    readonly property int tile: 116
    readonly property int columns: Math.max(1, Math.min(3, windows.length))

    implicitWidth: windows.length ? columns * (tile + 6) - 6 : empty.implicitWidth + 8
    implicitHeight: windows.length ? grid.implicitHeight : 24

    Component.onCompleted: Hyprland.refreshToplevels()

    Label {
        id: empty
        anchors.centerIn: parent
        visible: root.windows.length === 0
        text: "No windows"
        color: Theme.textDim
    }

    Grid {
        id: grid
        columns: root.columns
        spacing: 6

        Repeater {
            model: root.windows

            Rectangle {
                id: entry

                required property HyprlandToplevel modelData
                readonly property string app: modelData.wayland?.appId || modelData.lastIpcObject.class || ""

                width: root.tile
                height: 82
                radius: Theme.radiusSmall
                color: hover.hovered ? Theme.hover : Theme.raised

                IconImage {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 10
                    implicitSize: 40
                    source: Quickshell.iconPath(DesktopEntries.heuristicLookup(entry.app)?.icon ?? entry.app, "application-x-executable")
                }
                Label {
                    x: 8
                    y: 56
                    width: parent.width - 16
                    horizontalAlignment: Text.AlignHCenter
                    text: entry.modelData.title
                    elide: Text.ElideRight
                    font.pixelSize: 11
                }

                HoverHandler {
                    id: hover
                    cursorShape: Qt.PointingHandCursor
                }
                TapHandler {
                    onTapped: Hyprland.dispatch(`hl.dsp.focus({ window = "address:0x${entry.modelData.address.replace(/^0x/, "")}" })`)
                }
            }
        }
    }
}
