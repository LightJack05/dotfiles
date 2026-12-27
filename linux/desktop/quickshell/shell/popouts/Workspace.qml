import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets
import qs.components
import qs.config

// A live miniature of a workspace. Clicking a window goes to it, clicking next
// to one goes to the workspace.
Column {
    id: root

    property HyprlandWorkspace payload: null

    // Without the inactive windows of a group, and with a known position.
    readonly property var windows: (payload?.toplevels.values ?? []).filter(w => w.lastIpcObject.size && !w.lastIpcObject.hidden)

    readonly property HyprlandMonitor monitor: payload?.monitor ?? null
    // Rotated by 90 degrees.
    readonly property bool turned: (monitor?.lastIpcObject.transform ?? 0) % 2 === 1
    readonly property real screenWidth: monitor ? (turned ? monitor.height : monitor.width) / monitor.scale : 16
    readonly property real screenHeight: monitor ? (turned ? monitor.width : monitor.height) / monitor.scale : 9

    // Fits into 400 x 300.
    readonly property real factor: Math.min(400 / screenWidth, 300 / screenHeight)

    property string pointedAt: ""

    function goTo(): void {
        const selector = payload.id > 0 ? payload.id : JSON.stringify(`name:${payload.name}`);
        Hyprland.dispatch(`hl.dsp.focus({ workspace = ${selector} })`);
    }

    spacing: 8

    // Positions are only sent on request.
    Component.onCompleted: Hyprland.refreshToplevels()

    Connections {
        target: Hyprland

        function onRawEvent(event: HyprlandEvent): void {
            if (/^(openwindow|closewindow|movewindow|changefloatingmode|fullscreen)$/.test(event.name))
                refresh.restart();
        }
    }
    Timer {
        id: refresh
        interval: 80
        onTriggered: Hyprland.refreshToplevels()
    }

    ClippingRectangle {
        width: Math.round(root.screenWidth * root.factor)
        height: Math.round(root.screenHeight * root.factor)
        radius: Theme.radiusSmall
        color: Theme.raised

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.goTo()
        }

        Label {
            anchors.centerIn: parent
            visible: (root.payload?.toplevels.values.length ?? 0) === 0
            text: "No windows"
            color: Theme.textDim
        }

        Repeater {
            model: ScriptModel {
                values: root.windows
            }

            Item {
                id: entry

                required property HyprlandToplevel modelData
                readonly property var info: modelData.lastIpcObject
                readonly property string app: modelData.wayland?.appId || info.class || ""

                x: (info.at[0] - (root.monitor?.x ?? 0)) * root.factor
                y: (info.at[1] - (root.monitor?.y ?? 0)) * root.factor
                width: info.size[0] * root.factor
                height: info.size[1] * root.factor
                // Fullscreen above floating above tiled, then the last used first.
                z: (info.fullscreen > 0 ? 20000 : info.floating ? 10000 : 0) - (info.focusHistoryID ?? 0)

                ClippingRectangle {
                    anchors.fill: parent
                    radius: 4
                    color: "#1c1e29"

                    ScreencopyView {
                        id: picture
                        anchors.fill: parent
                        captureSource: entry.modelData.wayland
                        live: true
                        opacity: hasContent ? 1 : 0

                        Behavior on opacity {
                            NumberAnimation { duration: Theme.quick }
                        }
                    }

                    // Resizing a window ends its recording; start a new one.
                    Timer {
                        running: !picture.hasContent && entry.modelData.wayland !== null
                        repeat: true
                        interval: 250
                        onTriggered: {
                            picture.captureSource = null;
                            picture.captureSource = Qt.binding(() => entry.modelData.wayland);
                        }
                    }

                    Rectangle {
                        anchors.fill: parent
                        color: Theme.accent
                        opacity: hover.hovered ? 0.25 : 0

                        Behavior on opacity {
                            NumberAnimation { duration: Theme.quick }
                        }
                    }
                }

                Rectangle {
                    anchors.centerIn: icon
                    width: icon.width + 10
                    height: width
                    radius: Theme.radiusSmall
                    color: Theme.frame
                    visible: icon.visible
                }
                IconImage {
                    id: icon
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 10
                    implicitSize: 24
                    // Tiny windows are better off without.
                    visible: entry.width > 50 && entry.height > 50
                    source: Quickshell.iconPath(DesktopEntries.heuristicLookup(entry.app)?.icon ?? entry.app, "application-x-executable")
                }

                HoverHandler {
                    id: hover
                    onHoveredChanged: {
                        if (hovered)
                            root.pointedAt = entry.modelData.title;
                        else if (root.pointedAt === entry.modelData.title)
                            root.pointedAt = "";
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Hyprland.dispatch(`hl.dsp.focus({ window = "address:0x${entry.modelData.address.replace(/^0x/, "")}" })`)
                }
            }
        }
    }

    Label {
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        text: {
            const count = root.payload?.toplevels.values.length ?? 0;
            if (count === 0)
                return "";
            return root.pointedAt || `${count} ${count === 1 ? "window" : "windows"}`;
        }
        color: Theme.textDim
        font.pixelSize: 11
        elide: Text.ElideRight
    }
}
