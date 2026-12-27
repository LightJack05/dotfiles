import QtQuick
import Quickshell.Services.Mpris
import qs.components
import qs.config
import qs.services

Row {
    id: root

    readonly property MprisPlayer player: Players.player

    spacing: 14

    Component.onCompleted: {
        Players.held = true;
        Osd.trackCovers++;
    }
    Component.onDestruction: {
        Players.held = false;
        Osd.trackCovers--;
    }

    Cover {
        width: 116
        height: 116
    }

    Column {
        width: 220
        anchors.verticalCenter: parent.verticalCenter
        spacing: 4

        Label {
            width: parent.width
            text: root.player?.trackTitle || "Unknown title"
            font.pixelSize: 15
            elide: Text.ElideRight
        }
        Label {
            width: parent.width
            text: root.player?.trackArtist || root.player?.identity || ""
            color: Theme.textDim
            elide: Text.ElideRight
        }
        SeekBar {
            id: seek
            width: parent.width
        }
        Item {
            width: parent.width
            height: 34

            Label {
                height: parent.height
                visible: seek.known
                text: Players.time(root.player?.position ?? 0)
                color: Theme.textDim
                font.pixelSize: 11
            }
            PlayerButtons {
                anchors.centerIn: parent
            }
            Label {
                anchors.right: parent.right
                height: parent.height
                visible: seek.known
                text: Players.time(root.player?.length ?? 0)
                color: Theme.textDim
                font.pixelSize: 11
            }
        }
    }
}
