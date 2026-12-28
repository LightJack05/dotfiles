import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.services

// A handful of sparks flying apart. A small window of its own that only exists
// while they fly, so that the frame needn't be redrawn.
PanelWindow {
    id: window

    property point place
    property color tint
    property int count: 0
    property real progress: 1
    // Direction, distance, size and turn of every spark
    property var sparks: []

    readonly property bool busy: flight.running

    function fire(where: ShellScreen, x: real, y: real, color: color, amount: int): void {
        screen = where;
        place = Qt.point(x, y);
        tint = color;
        count = amount;
        const list = [];
        for (let i = 0; i < amount; i++) {
            list.push({
                angle: 2 * Math.PI * (i + Math.random() * 0.8) / amount,
                reach: 22 + Math.random() * 44,
                size: 7 + Math.random() * 8,
                turn: (Math.random() - 0.5) * 220,
                pale: Math.random() < 0.35
            });
        }
        sparks = list;
        flight.restart();
    }

    NumberAnimation {
        id: flight
        target: window
        property: "progress"
        from: 0
        to: 1
        duration: 620
    }

    visible: busy
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    mask: Region {}
    WlrLayershell.namespace: "quickshell-life"
    WlrLayershell.layer: WlrLayer.Overlay
    implicitWidth: 180
    implicitHeight: 180
    anchors.top: true
    anchors.left: true
    margins.left: place.x - width / 2
    margins.top: place.y - height / 2

    Repeater {
        model: window.count

        Icon {
            required property int index
            readonly property var spark: window.sparks[index] ?? { angle: 0, reach: 0, size: 0, turn: 0, pale: false }
            // Fast at first, then floating
            readonly property real way: 1 - Math.pow(1 - window.progress, 3)

            x: window.width / 2 + Math.cos(spark.angle) * spark.reach * way - width / 2
            // A bit of gravity in the end
            y: window.height / 2 + Math.sin(spark.angle) * spark.reach * way + 16 * window.progress * window.progress - height / 2
            code: 0xf0ae2
            font.pixelSize: Math.max(1, spark.size)
            color: spark.pale ? Qt.lighter(window.tint, 1.6) : window.tint
            rotation: spark.turn * way
            scale: window.progress < 0.25 ? window.progress * 4 : 1 - (window.progress - 0.25) / 0.75
        }
    }
}
