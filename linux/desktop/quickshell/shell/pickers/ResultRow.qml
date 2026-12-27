import QtQuick

// Base of a result: moving the pointer selects, clicking picks.
Item {
    id: root

    required property int index
    readonly property ListView list: ListView.view
    readonly property bool current: ListView.isCurrentItem

    width: list?.width ?? 0

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPositionChanged: event => {
            if (root.list.gate.moved(this, event))
                root.list.currentIndex = root.index;
        }
        onClicked: {
            root.list.currentIndex = root.index;
            root.list.picked(root.index);
        }
    }
}
