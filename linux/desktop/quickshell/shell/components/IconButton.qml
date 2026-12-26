import QtQuick
import qs.config

Rectangle {
    id: root

    property alias code: icon.code

    signal clicked

    implicitWidth: 28
    implicitHeight: 28
    radius: Theme.radiusSmall
    color: hover.hovered ? Theme.hover : "transparent"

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
        onTapped: root.clicked()
    }
}
