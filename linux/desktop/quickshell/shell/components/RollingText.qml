import QtQuick
import qs.config
import qs.services

// Text whose letters roll upwards when they change, like the drum of a counter.
Row {
    id: root

    property string text

    clip: true

    Repeater {
        model: root.text.length

        Item {
            id: digit

            required property int index
            readonly property string wanted: root.text[index] ?? ""
            property string old: wanted
            property string shown: wanted
            property real roll: 1

            width: current.implicitWidth
            height: root.height

            onWantedChanged: {
                if (!Life.sparkles) {
                    shown = wanted;
                    return;
                }
                old = shown;
                shown = wanted;
                turn.restart();
            }

            NumberAnimation {
                id: turn
                target: digit
                property: "roll"
                from: 0
                to: 1
                // One after the other
                duration: 420 + 70 * digit.index
                easing.type: Easing.OutBack
                easing.overshoot: 1.4
            }

            Label {
                height: parent.height
                visible: digit.roll < 1
                y: -digit.roll * digit.height
                text: digit.old
                opacity: 1 - digit.roll
            }
            Label {
                id: current
                height: parent.height
                y: (1 - digit.roll) * digit.height
                text: digit.shown
            }
        }
    }
}
