import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Wayland
import qs.components
import qs.config
import qs.services

// The big player, growing out of the bottom border with the spectrum behind it.
// Space plays and pauses, left and right skip.
PanelWindow {
    id: window

    property bool open: false
    readonly property MprisPlayer player: Players.player
    readonly property int base: Monitors.covered(screen) || !Visibility.shown ? 0 : Theme.border

    readonly property int boxWidth: 640
    readonly property int boxHeight: 226

    onOpenChanged: {
        Osd.trackCovers += open ? 1 : -1;
        if (open) {
            if (!visible)
                screen = Quickshell.screens.find(s => s.name === Monitors.focused) ?? Quickshell.screens[0];
            keys.forceActiveFocus();
        }
    }
    onVisibleChanged: {
        Spectrum.watchers += visible ? 1 : -1;
        Spectrum.smoothWatchers += visible ? 1 : -1;
    }

    // Bound in Hyprland as quickshell:player.
    GlobalShortcut {
        name: "player"
        description: "Music player"
        onPressed: window.open = !window.open
    }
    IpcHandler {
        target: "player"

        function toggle(): void { window.open = !window.open; }
    }

    Reveal {
        id: reveal
        target: window.open ? window.boxHeight : 0
    }

    visible: open || reveal.value > 0
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "quickshell"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    MouseArea {
        id: keys
        anchors.fill: parent
        focus: true
        onClicked: window.open = false

        Keys.onPressed: event => {
            event.accepted = true;
            if (event.key === Qt.Key_Escape)
                window.open = false;
            else if (event.key === Qt.Key_Space && window.player)
                window.player.togglePlaying();
            else if (event.key === Qt.Key_Right && window.player?.canGoNext)
                window.player.next();
            else if (event.key === Qt.Key_Left && window.player?.canGoPrevious)
                window.player.previous();
            else
                event.accepted = false;
        }
    }

    Bump {
        anchors.fill: parent
        screen: window.screen
        base: window.base
        center: width / 2
        length: window.boxWidth
        depth: reveal.value
    }

    Item {
        id: box

        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height - window.base - reveal.value
        width: window.boxWidth
        height: window.boxHeight

        // Clicks on the player don't close it.
        MouseArea {
            anchors.fill: parent
        }

        Row {
            id: bars

            readonly property real step: width / Spectrum.count

            x: Theme.radius
            width: parent.width - 2 * Theme.radius
            height: parent.height - 20
            anchors.bottom: parent.bottom
            opacity: 0.28

            Repeater {
                model: Spectrum.count

                Item {
                    required property int index

                    width: bars.step
                    height: bars.height

                    Rectangle {
                        anchors.bottom: parent.bottom
                        x: 2
                        width: parent.width - 4
                        height: Math.max(3, Spectrum.levels[parent.index] * parent.height)
                        topLeftRadius: 4
                        topRightRadius: 4
                        color: Players.tint
                    }
                }
            }
        }

        Cover {
            id: cover
            x: 24
            anchors.verticalCenter: parent.verticalCenter
            width: 178
            height: 178
            radius: 16
        }

        Column {
            anchors.left: cover.right
            anchors.leftMargin: 24
            anchors.right: parent.right
            anchors.rightMargin: 24
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            Label {
                width: parent.width
                text: window.player ? window.player.trackTitle || "Unknown title" : "Nothing is playing"
                font.pixelSize: 21
                font.weight: Font.Bold
                elide: Text.ElideRight
            }
            Label {
                width: parent.width
                text: [window.player?.trackArtist, window.player?.trackAlbum].filter(t => t).join("  ·  ") || window.player?.identity || ""
                color: Theme.textDim
                elide: Text.ElideRight
            }
            Item {
                width: 1
                height: 4
            }
            SeekBar {
                id: seek
                width: parent.width
                thickness: 7
            }
            Item {
                width: parent.width
                height: 16
                visible: seek.known

                Label {
                    text: Players.time(window.player?.position ?? 0)
                    color: Theme.textDim
                    font.pixelSize: 11
                }
                Label {
                    anchors.right: parent.right
                    text: Players.time(window.player?.length ?? 0)
                    color: Theme.textDim
                    font.pixelSize: 11
                }
            }
            Item {
                width: parent.width
                height: 44

                PlayerButtons {
                    anchors.verticalCenter: parent.verticalCenter
                    size: 36
                }
                Row {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 10

                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Announce tracks"
                        color: Theme.textDim
                        font.pixelSize: 12
                    }
                    Toggle {
                        checked: Players.announce
                        onToggled: Players.announce = !Players.announce
                    }
                }
            }
        }
    }
}
