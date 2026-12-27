import QtQuick
import qs.config
import qs.services

// Position in the current track. Keeps its place when the player has none.
Item {
    id: root

    readonly property var player: Players.player
    readonly property bool known: (player?.lengthSupported ?? false) && player.length > 0
    property int thickness: 5

    implicitHeight: 16
    opacity: known ? 1 : 0

    // The position isn't announced while playing.
    Timer {
        running: Players.playing && root.visible
        interval: 500
        repeat: true
        onTriggered: root.player.positionChanged()
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: root.thickness
        radius: height / 2
        color: Theme.hover

        Rectangle {
            width: root.known ? parent.width * Math.min(1, root.player.position / root.player.length) : 0
            height: parent.height
            radius: parent.radius
            color: Players.tint
        }
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.known && root.player.canSeek
        cursorShape: Qt.PointingHandCursor
        onClicked: event => root.player.position = event.x / width * root.player.length
    }
}
