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

        Behavior on x {
            NumberAnimation { duration: Theme.openDuration; easing.type: Easing.OutBack; easing.overshoot: 2 }
        }
    }

    HoverHandler {
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        onTapped: {
            // Switching something on is a reason to be happy.
            if (!root.checked)
                Life.spark(root, Theme.yellow, 9);
            root.toggled();
        }
    }
}
