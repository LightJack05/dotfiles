import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.components
import qs.config
import qs.services

// The slider that grows out of the bottom border for a moment. It has its own
// layer above fullscreen windows, where the rest of the shell is hidden.
PanelWindow {
    id: window

    readonly property bool volume: Osd.kind === "volume"
    readonly property real value: volume ? Audio.volume : Brightness.value

    // Without the border, grow out of the screen edge.
    readonly property int base: Hyprland.monitorFor(screen)?.activeWorkspace?.hasFullscreen ? 0 : Theme.border

    readonly property int boxWidth: 300
    readonly property int boxHeight: 56
    property real depth: Osd.shown ? boxHeight : 0

    Behavior on depth {
        NumberAnimation {
            duration: Osd.shown ? Theme.openDuration : Theme.closeDuration
            easing.type: Osd.shown ? Easing.OutBack : Easing.OutCubic
            easing.overshoot: Theme.overshoot
        }
    }

    screen: Quickshell.screens.find(s => s.name === Monitors.focused) ?? Quickshell.screens[0]
    visible: Osd.shown || depth > 0
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    mask: Region {}
    WlrLayershell.namespace: "quickshell"
    WlrLayershell.layer: WlrLayer.Overlay
    implicitWidth: boxWidth + 2 * Theme.radius + 2
    // Room for the overshoot.
    implicitHeight: boxHeight + 24
    anchors.bottom: true

    Shape {
        id: shape

        readonly property string outline: {
            const d = Math.max(0, window.depth);
            const r = Math.min(Theme.radius, d / 2);
            const bottom = height - window.base;
            const x0 = (width - window.boxWidth) / 2;
            const x1 = x0 + window.boxWidth;
            const arc = (sweep, x, y) => `A ${r} ${r} 0 0 ${sweep} ${x} ${y} `;
            return `M ${x0 - r} ${bottom} ` + arc(0, x0, bottom - r) + `L ${x0} ${bottom - d + r} ` + arc(1, x0 + r, bottom - d)
                + `L ${x1 - r} ${bottom - d} ` + arc(1, x1, bottom - d + r) + `L ${x1} ${bottom - r} ` + arc(0, x1 + r, bottom);
        }

        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: Theme.frame
            strokeWidth: -1
            PathSvg { path: shape.outline + "Z" }
        }
        ShapePath {
            fillColor: "transparent"
            strokeColor: Theme.outline
            strokeWidth: 1
            PathSvg { path: shape.outline }
        }
    }

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        // Moves with the box.
        y: parent.height - window.base - window.depth + (window.boxHeight - height) / 2
        spacing: 6

        Slider {
            width: 226
            interactive: false
            value: window.value
            icon: window.volume ? Audio.icon : Brightness.icon
            fill: !window.volume ? Theme.yellow : Audio.muted ? Theme.textDim : Theme.accent
        }
        Label {
            width: 40
            height: 28
            horizontalAlignment: Text.AlignRight
            text: `${Math.round(window.value * 100)}%`
        }
    }
}
