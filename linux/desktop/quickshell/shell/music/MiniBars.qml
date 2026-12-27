import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services

// The little bars next to the song title in the bar. A window of its own, as
// moving them inside the frame would redraw the whole screen every time.
PanelWindow {
    id: window

    required property Item place
    required property bool shown

    // Follows the place in the bar, which moves with the modules around it.
    property point position

    function follow(): void {
        if (shown)
            position = place.mapToItem(null, 0, 0);
    }

    onShownChanged: follow()
    onVisibleChanged: Spectrum.watchers += visible ? 1 : -1
    Component.onDestruction: {
        if (visible)
            Spectrum.watchers--;
    }

    Timer {
        running: window.shown
        interval: 200
        repeat: true
        triggeredOnStart: true
        onTriggered: window.follow()
    }

    // Low, middle and high notes. This small, a few times a second look lively
    // enough and cost much less.
    property var levels: [0, 0, 0, 0]

    Timer {
        running: window.visible
        interval: 80
        repeat: true
        onTriggered: window.levels = [1, 5, 11, 19].map(i => Math.min(1, Spectrum.levels[i] * 1.1))
    }

    visible: shown && Players.playing
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    mask: Region {}
    WlrLayershell.namespace: "quickshell-bars"
    WlrLayershell.layer: WlrLayer.Top
    implicitWidth: 16
    implicitHeight: 16
    anchors.top: true
    anchors.left: true
    margins.left: position.x
    margins.top: (Theme.barHeight - height) / 2

    Row {
        anchors.fill: parent
        spacing: 2

        Repeater {
            model: 4

            Item {
                id: bar

                required property int index

                width: 2.5
                height: parent.height

                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: Math.max(3, window.levels[bar.index] * parent.height)
                    radius: 1.2
                    color: Players.tint
                }
            }
        }
    }
}
