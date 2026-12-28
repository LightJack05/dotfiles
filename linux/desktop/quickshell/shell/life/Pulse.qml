import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services

// Two lights that start at the bar, run down both sides of the frame and meet at
// the bottom.
PanelWindow {
    id: window

    required property ShellScreen modelData

    property color tint
    property real progress: 1

    // The inside of the frame, from the middle of the bar to the middle of the
    // bottom border.
    readonly property real half: width / 2 - Theme.border
    readonly property real side: height - Theme.barHeight - Theme.border
    readonly property real way: 2 * half + side

    // Point at a distance from the start, on the right side
    function at(distance: real): point {
        const right = width - Theme.border;
        const bottom = height - Theme.border;
        if (distance < half)
            return Qt.point(width / 2 + distance, Theme.barHeight);
        if (distance < half + side)
            return Qt.point(right, Theme.barHeight + distance - half);
        return Qt.point(right - (distance - half - side), bottom);
    }

    Connections {
        target: Life

        function onPulse(color: color): void {
            // Nobody would see it below a fullscreen window.
            if (Monitors.covered(window.modelData) || !Visibility.shown)
                return;
            window.tint = color;
            run.restart();
        }
    }

    NumberAnimation {
        id: run
        target: window
        property: "progress"
        from: 0
        to: 1
        duration: 1300
        easing.type: Easing.InOutQuad
    }

    screen: modelData
    visible: run.running
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    mask: Region {}
    WlrLayershell.namespace: "quickshell-life"
    WlrLayershell.layer: WlrLayer.Top

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    component Light: Repeater {
        id: light

        required property bool mirrored

        model: 46

        Rectangle {
            required property int index

            readonly property real fade: 1 - index / 46
            readonly property real distance: window.progress * (window.way + 260) - index * 5.5
            readonly property point place: window.at(Math.max(0, Math.min(window.way, distance)))

            visible: distance > 0 && distance < window.way
            width: index === 0 ? 11 : 2 + 6 * fade
            height: width
            radius: width / 2
            x: (light.mirrored ? window.width - place.x : place.x) - width / 2
            y: place.y - height / 2
            color: index < 3 ? Qt.lighter(window.tint, 1.5) : window.tint
            opacity: fade * fade

            // Glow around the front
            Rectangle {
                visible: parent.index < 14
                anchors.centerIn: parent
                width: 3.4 * parent.width
                height: width
                radius: width / 2
                color: Qt.alpha(window.tint, 0.13)
            }
        }
    }

    Light { mirrored: false }
    Light { mirrored: true }
}
