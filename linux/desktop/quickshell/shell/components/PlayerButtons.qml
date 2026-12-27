import QtQuick
import qs.config
import qs.services

Row {
    id: root

    property int size: 28

    spacing: 6

    component Skip: IconButton {
        anchors.verticalCenter: parent.verticalCenter
        implicitWidth: root.size
        implicitHeight: root.size
    }

    Skip {
        code: 0xf04ae
        enabled: Players.player?.canGoPrevious ?? false
        onClicked: Players.player.previous()
    }
    IconButton {
        implicitWidth: root.size + 6
        implicitHeight: root.size + 6
        radius: width / 2
        fill: Players.tint
        iconColor: Theme.accentText
        code: Players.playing ? 0xf03e4 : 0xf040a
        enabled: Players.player !== null
        onClicked: Players.player.togglePlaying()
    }
    Skip {
        code: 0xf04ad
        enabled: Players.player?.canGoNext ?? false
        onClicked: Players.player.next()
    }
}
