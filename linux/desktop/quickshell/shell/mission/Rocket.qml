import QtQuick
import qs.components
import qs.config

// Lifts off once when Mission Control opens.
Item {
    id: root

    // 0 on the ground, 1 out of sight
    property real progress: 0

    function launch(): void {
        flight.restart();
    }

    visible: progress > 0 && progress < 1

    NumberAnimation {
        id: flight
        target: root
        property: "progress"
        from: 0
        to: 1
        duration: 2100
        easing.type: Easing.InQuad
    }

    // A path that bends to the right while climbing
    function at(p: real): point {
        return Qt.point(width * (0.1 + 0.82 * p * p), height * (1.05 - 1.2 * p));
    }

    Repeater {
        model: 16

        Rectangle {
            required property int index

            readonly property real lag: (index + 1) * 0.018
            readonly property point place: root.at(Math.max(0, root.progress - lag))

            visible: root.progress > lag
            width: 9 - index * 0.35 + 3 * Math.sin(index * 5 + root.progress * 60)
            height: width
            radius: width / 2
            x: place.x - width / 2 + Math.sin(index * 9) * index * 0.5
            y: place.y - height / 2
            color: index < 4 ? Theme.yellow : index < 8 ? Theme.orange : Theme.textDim
            opacity: 0.85 * (1 - index / 16)
        }
    }

    Icon {
        readonly property point place: root.at(root.progress)
        readonly property point ahead: root.at(root.progress + 0.01)

        x: place.x - width / 2
        y: place.y - height / 2
        code: 0xf14de
        font.pixelSize: 26
        color: Theme.text
        // The symbol itself points to the upper right.
        rotation: Math.atan2(ahead.y - place.y, ahead.x - place.x) * 180 / Math.PI + 45
    }
}
