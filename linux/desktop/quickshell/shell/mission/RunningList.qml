import QtQuick
import qs.components
import qs.config

// Column with things that are running: a dot, a name and a value.
Item {
    id: root

    property string title
    property int icon
    // Shown next to the title
    property string count
    // { name, value, color }
    property var entries: []
    property string none: "None"

    signal clicked

    // Reaches a bit around the content
    Rectangle {
        anchors.fill: parent
        anchors.margins: -9
        radius: 12
        color: pointed.hovered ? Theme.raised : "transparent"

        Behavior on color {
            ColorAnimation { duration: Theme.quick }
        }
    }
    HoverHandler {
        id: pointed
        cursorShape: Qt.PointingHandCursor
    }
    MouseArea {
        anchors.fill: parent
        anchors.margins: -9
        onClicked: root.clicked()
    }

    readonly property int row: 21
    readonly property int fitting: Math.floor((height - 30) / row)

    Icon {
        id: symbol
        height: 20
        code: root.icon
        font.pixelSize: 15
        color: Theme.accent
    }
    Label {
        id: heading
        anchors.left: symbol.right
        anchors.leftMargin: 8
        height: 20
        text: root.title
        font.pixelSize: 13
    }
    Label {
        anchors.right: parent.right
        height: 20
        text: root.count
        font.pixelSize: 11
        color: Theme.textDim
    }

    Label {
        y: 30
        visible: root.entries.length === 0
        text: root.none
        color: Theme.textDim
        font.pixelSize: 12
        font.weight: Font.Normal
    }

    Column {
        y: 30
        width: parent.width

        Repeater {
            model: root.entries.slice(0, root.fitting)

            Item {
                id: entry

                required property var modelData

                width: root.width
                height: root.row

                Hint { text: entry.modelData.hint ?? "" }

                Rectangle {
                    id: dot
                    anchors.verticalCenter: parent.verticalCenter
                    width: 7
                    height: 7
                    radius: 3.5
                    color: entry.modelData.color
                }
                Label {
                    anchors.left: dot.right
                    anchors.leftMargin: 9
                    anchors.right: amount.left
                    anchors.rightMargin: 8
                    height: parent.height
                    text: entry.modelData.name
                    elide: Text.ElideRight
                    font.pixelSize: 12
                    font.weight: Font.Medium
                }
                Label {
                    id: amount
                    anchors.right: parent.right
                    height: parent.height
                    text: entry.modelData.value
                    color: Theme.textDim
                    font.pixelSize: 11
                }
            }
        }
    }
}
