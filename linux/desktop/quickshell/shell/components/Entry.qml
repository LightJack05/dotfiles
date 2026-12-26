import QtQuick
import qs.config

// List row with an icon, a title and an optional second line.
Rectangle {
    id: root

    property alias icon: icon.code
    property color iconColor: Theme.text
    property alias title: title.text
    property alias subtitle: subtitle.text
    // Icon at the right end, 0 for none.
    property int badge: 0
    property bool active: false

    signal clicked

    width: parent?.width ?? 0
    implicitHeight: 38
    radius: Theme.radiusSmall
    color: active ? Theme.accent : hover.hovered ? Theme.hover : Theme.raised

    Behavior on color {
        ColorAnimation { duration: Theme.quick }
    }

    Icon {
        id: icon
        x: 11
        width: 18
        horizontalAlignment: Text.AlignHCenter
        anchors.verticalCenter: parent.verticalCenter
        color: root.active ? Theme.accentText : root.iconColor
    }

    Column {
        anchors.left: icon.right
        anchors.leftMargin: 10
        anchors.right: parent.right
        anchors.rightMargin: root.badge ? 34 : 12
        anchors.verticalCenter: parent.verticalCenter

        Label {
            id: title
            width: parent.width
            elide: Text.ElideRight
            color: root.active ? Theme.accentText : Theme.text
        }
        Label {
            id: subtitle
            width: parent.width
            visible: text !== ""
            elide: Text.ElideRight
            font.pixelSize: 11
            color: root.active ? Theme.accentText : Theme.textDim
        }
    }

    Icon {
        visible: root.badge > 0
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        code: root.badge
        font.pixelSize: 13
        color: root.active ? Theme.accentText : Theme.textDim
    }

    HoverHandler {
        id: hover
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        onTapped: root.clicked()
    }
}
