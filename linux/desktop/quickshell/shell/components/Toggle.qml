import QtQuick
import qs.config
import qs.services

Rectangle {
    id: root

    property bool checked

    signal toggled

    implicitWidth: 40
    implicitHeight: 22
    radius: height / 2
    color: checked ? Theme.accent : Theme.hover

    Behavior on color {
        ColorAnimation { duration: Theme.quick }
    }

    Rectangle {
        x: root.checked ? root.width - width - 3 : 3
        anchors.verticalCenter: parent.verticalCenter
        width: 16
        height: 16
        radius: 8
        color: root.checked ? Theme.accentText : Theme.text

        // Stretches on its way like a drop.
        transform: Scale {
            id: drop
            origin.x: 8
            origin.y: 8
            yScale: 1 / xScale
        }

        Behavior on x {
            NumberAnimation { duration: Theme.openDuration; easing.type: Easing.OutBack; easing.overshoot: 2 }
        }
    }

    onCheckedChanged: {
        if (Life.playful && visible)
            slide.restart();
    }
    SequentialAnimation {
        id: slide
        NumberAnimation { target: drop; property: "xScale"; to: 1.45; duration: 150; easing.type: Easing.OutQuad }
        NumberAnimation { target: drop; property: "xScale"; to: 1; duration: 700; easing.type: Easing.OutElastic; easing.period: 0.55 }
    }

    HoverHandler {
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        onTapped: {
            root.toggled();
        }
    }
}
