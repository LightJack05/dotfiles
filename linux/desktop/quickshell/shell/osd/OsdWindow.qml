import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.config
import qs.services

// The slider or track that grows out of the bottom border for a moment. It has its own
// layer above fullscreen windows, where the rest of the shell is hidden.
PanelWindow {
    id: window

    readonly property bool volume: Osd.kind === "volume"
    readonly property bool track: Osd.kind === "track"
    readonly property bool flight: Osd.kind === "flight"
    readonly property real value: volume ? Audio.volume : Brightness.value

    // Without the border, grow out of the screen edge.
    readonly property int base: Monitors.covered(screen) ? 0 : Theme.border

    readonly property int boxWidth: track ? 380 : 300
    readonly property int boxHeight: track ? 72 : 56
    readonly property real depth: reveal.value

    Reveal {
        id: reveal
        target: Osd.shown ? window.boxHeight : 0
    }

    screen: Quickshell.screens.find(s => s.name === Monitors.focused) ?? Quickshell.screens[0]
    visible: Osd.shown || depth > 0
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    mask: Region {}
    WlrLayershell.namespace: "quickshell"
    WlrLayershell.layer: WlrLayer.Overlay
    implicitWidth: boxWidth + 2 * Theme.radius + 2
    // Room for the overshoot and the bulge.
    implicitHeight: boxHeight + 48
    anchors.bottom: true

    Bump {
        anchors.fill: parent
        screen: window.screen
        base: window.base
        center: width / 2
        length: window.boxWidth
        depth: window.depth
        wobble: reveal.wobble
    }

    Item {
        visible: window.track
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height - window.base - window.depth
        width: window.boxWidth
        height: window.boxHeight

        Cover {
            id: cover
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            width: 48
            height: 48
            radius: Theme.radiusSmall
        }
        Column {
            anchors.left: cover.right
            anchors.leftMargin: 12
            anchors.right: action.left
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            Label {
                width: parent.width
                text: Players.player?.trackTitle ?? ""
                font.pixelSize: 14
                elide: Text.ElideRight
            }
            Label {
                width: parent.width
                text: Players.player?.trackArtist || Players.player?.identity || ""
                color: Theme.textDim
                font.pixelSize: 12
                elide: Text.ElideRight
            }
        }
        Rectangle {
            id: action
            anchors.right: parent.right
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            width: 34
            height: 34
            radius: 17
            color: Players.tint

            Icon {
                anchors.centerIn: parent
                code: Osd.action
                font.pixelSize: 18
                color: Theme.accentText
            }
        }
    }

    Row {
        visible: window.flight
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height - window.base - window.depth + (window.boxHeight - height) / 2
        spacing: 12

        Icon {
            height: 28
            code: Flight.active ? 0xf001d : 0xf001e
            font.pixelSize: 22
            color: Flight.active ? Theme.orange : Theme.text
        }
        Label {
            height: 28
            text: Flight.active ? "Flight mode on" : "Flight mode off"
            font.pixelSize: 14
        }
    }

    Row {
        visible: !window.track && !window.flight
        anchors.horizontalCenter: parent.horizontalCenter
        // Moves with the box.
        y: parent.height - window.base - window.depth + (window.boxHeight - height) / 2
        spacing: 6

        Slider {
            width: 226
            interactive: false
            value: window.value
            icon: window.volume ? Audio.icon : Brightness.icon
            fill: !window.volume ? Theme.yellow : Audio.muted ? Theme.textDim : Theme.accent
        }
        Label {
            width: 40
            height: 28
            horizontalAlignment: Text.AlignRight
            text: `${Math.round(window.value * 100)}%`
        }
    }
}
