import QtQuick
import qs.config

// Thick slider with an icon inside, from 0 to 1.
Item {
    id: root

    property real value
    property int icon
    property color fill: Theme.accent
    property bool interactive: true

    // While dragging, follow the pointer instead of waiting for the device.
    readonly property bool dragging: area.pressed
    property real dragged
    readonly property real shown: Math.max(0, Math.min(1, dragging ? dragged : value))

    signal moved(value: real)

    implicitWidth: 200
    implicitHeight: 28

    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusSmall
        color: Theme.raised
    }

    Rectangle {
        // Never narrower than the icon.
        width: root.height + (root.width - root.height) * root.shown
        height: parent.height
        radius: Theme.radiusSmall
        color: root.fill

        Behavior on width {
            enabled: !root.dragging
            NumberAnimation { duration: Theme.quick; easing.type: Easing.OutCubic }
        }
        Behavior on color {
            ColorAnimation { duration: Theme.quick }
        }
    }

    Icon {
        width: root.height
        height: root.height
        horizontalAlignment: Text.AlignHCenter
        code: root.icon
        color: Theme.accentText
    }

    MouseArea {
        id: area

        function follow(x: real): void {
            root.dragged = Math.max(0, Math.min(1, (x - root.height / 2) / (root.width - root.height)));
            root.moved(root.dragged);
        }

        anchors.fill: parent
        enabled: root.interactive
        preventStealing: true
        cursorShape: Qt.PointingHandCursor
        onPressed: event => follow(event.x)
        onPositionChanged: event => follow(event.x)
        onWheel: event => root.moved(Math.max(0, Math.min(1, root.value + event.angleDelta.y / 120 * 0.05)))
    }
}
