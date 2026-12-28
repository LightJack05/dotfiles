import QtQuick
import qs.components
import qs.config

// Name, value and a bar.
Item {
    id: root

    property string name
    property string value
    property real level
    property color tint: Theme.accent
    // Whether a high level is good, as with a battery.
    property bool full: false
    property string hint

    width: parent?.width ?? 0
    implicitHeight: 32

    Hint { text: root.hint }

    Label {
        width: parent.width - amount.width - 8
        text: root.name
        font.pixelSize: 12
        elide: Text.ElideRight
    }
    Label {
        id: amount
        anchors.right: parent.right
        text: root.value
        font.pixelSize: 12
        color: Theme.textDim
    }
    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 7
        radius: 3.5
        color: Theme.hover

        Rectangle {
            width: Math.max(height, parent.width * Math.min(1, root.level))
            height: parent.height
            radius: parent.radius
            color: root.level > 0.9 && !root.full ? Theme.red : root.tint

            Behavior on width {
                NumberAnimation { duration: 600; easing.type: Easing.OutCubic }
            }
        }
    }
}
