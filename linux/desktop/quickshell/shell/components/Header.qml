import QtQuick
import qs.config

// Popout title with controls on the right.
Item {
    id: root

    property alias text: title.text
    default property alias controls: row.data

    width: parent?.width ?? 0
    implicitHeight: 28

    Label {
        id: title
        x: 4
        height: parent.height
        font.pixelSize: 15
    }

    Row {
        id: row
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8
    }
}
