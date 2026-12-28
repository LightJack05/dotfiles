import QtQuick
import qs.components
import qs.config
import qs.services

// Quick settings button.
Rectangle {
    id: root

    property alias icon: icon.code
    property alias title: title.text
    property alias subtitle: subtitle.text
    property bool active: false
    property color tint: Theme.accent
    // For narrow places
    property bool compact: false

    signal clicked

    implicitHeight: 54
    radius: Theme.radius
    color: active ? (hover.hovered ? Qt.lighter(tint, 1.1) : tint) : hover.hovered ? Theme.hover : Theme.raised
    scale: tap.pressed ? 0.95 : 1

    Behavior on color {
        ColorAnimation { duration: Theme.quick }
    }
    Behavior on scale {
        NumberAnimation { duration: Theme.quick; easing.type: Easing.OutBack; easing.overshoot: 3 }
    }

    Icon {
        id: icon
        x: root.compact ? 9 : 14
        width: 22
        horizontalAlignment: Text.AlignHCenter
        anchors.verticalCenter: parent.verticalCenter
        font.pixelSize: 20
        transform: Hop { id: leap; height: 9 }
        color: root.active ? Theme.accentText : Theme.text
    }

    Column {
        anchors.left: icon.right
        anchors.leftMargin: root.compact ? 7 : 12
        anchors.right: parent.right
        anchors.rightMargin: root.compact ? 5 : 10
        anchors.verticalCenter: parent.verticalCenter

        Label {
            id: title
            width: parent.width
            font.pixelSize: root.compact ? 12 : Theme.fontSize
            elide: Text.ElideRight
            color: root.active ? Theme.accentText : Theme.text
        }
        Label {
            id: subtitle
            visible: text !== ""
            width: parent.width
            elide: Text.ElideRight
            font.pixelSize: 11
            color: root.active ? Theme.accentText : Theme.textDim
        }
    }

    HoverHandler {
        id: hover
        cursorShape: Qt.PointingHandCursor
    }
    TapHandler {
        id: tap
        onTapped: {
            if (Life.playful)
                leap.play();
            root.clicked();
        }
    }
}
