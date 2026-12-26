import QtQuick
import Quickshell.Services.Mpris
import Quickshell.Widgets
import qs.components
import qs.config
import qs.services

Row {
    id: root

    readonly property MprisPlayer player: Players.player

    function time(seconds: real): string {
        const s = Math.max(0, Math.floor(seconds));
        return `${Math.floor(s / 60)}:${String(s % 60).padStart(2, "0")}`;
    }

    spacing: 14

    Component.onCompleted: Players.held = true
    Component.onDestruction: Players.held = false

    // The position isn't announced while playing.
    Timer {
        running: Players.playing
        interval: 500
        repeat: true
        onTriggered: root.player.positionChanged()
    }

    ClippingRectangle {
        width: 116
        height: 116
        radius: Theme.radius
        color: Theme.raised

        Icon {
            anchors.centerIn: parent
            code: 0xf075a
            font.pixelSize: 40
            color: Players.tint
        }
        Image {
            anchors.fill: parent
            source: Players.art
            sourceSize: Qt.size(232, 232)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }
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

        Item {
            id: bar

            readonly property bool known: (root.player?.lengthSupported ?? false) && root.player.length > 0

            width: parent.width
            height: 16
            opacity: known ? 1 : 0

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: 5
                radius: 2.5
                color: Theme.hover

                Rectangle {
                    width: bar.known ? parent.width * Math.min(1, root.player.position / root.player.length) : 0
                    height: parent.height
                    radius: parent.radius
                    color: Players.tint
                }
            }

            MouseArea {
                anchors.fill: parent
                enabled: bar.known && root.player.canSeek
                cursorShape: Qt.PointingHandCursor
                onClicked: event => root.player.position = event.x / width * root.player.length
            }
        }

        Item {
            width: parent.width
            height: 34

            Label {
                height: parent.height
                visible: bar.known
                text: root.time(root.player?.position ?? 0)
                color: Theme.textDim
                font.pixelSize: 11
            }
            Row {
                anchors.centerIn: parent
                spacing: 6

                IconButton {
                    anchors.verticalCenter: parent.verticalCenter
                    code: 0xf04ae
                    enabled: root.player?.canGoPrevious ?? false
                    onClicked: root.player.previous()
                }
                IconButton {
                    implicitWidth: 34
                    implicitHeight: 34
                    radius: 17
                    fill: Players.tint
                    iconColor: Theme.accentText
                    code: Players.playing ? 0xf03e4 : 0xf040a
                    onClicked: root.player.togglePlaying()
                }
                IconButton {
                    anchors.verticalCenter: parent.verticalCenter
                    code: 0xf04ad
                    enabled: root.player?.canGoNext ?? false
                    onClicked: root.player.next()
                }
            }
            Label {
                anchors.right: parent.right
                height: parent.height
                visible: bar.known
                text: root.time(root.player?.length ?? 0)
                color: Theme.textDim
                font.pixelSize: 11
            }
        }
    }
}
