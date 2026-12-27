import QtQuick
import qs.config

Rectangle {
    id: root

    property alias code: icon.code
    property color fill: "transparent"
    property alias iconColor: icon.color

    signal clicked

    implicitWidth: 28
    implicitHeight: 28
    radius: Theme.radiusSmall
    color: fill.a > 0 ? (hover.hovered ? Qt.lighter(fill, 1.15) : fill) : hover.hovered ? Theme.hover : "transparent"
    opacity: enabled ? 1 : 0.35

    Behavior on color {
        ColorAnimation { duration: Theme.quick }
    }

    Icon {
        id: icon
        anchors.centerIn: parent
    }

    HoverHandler {
        id: hover
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        // Keeps the click from what is below.
        gesturePolicy: TapHandler.ReleaseWithinBounds
        onTapped: root.clicked()
    }
}
