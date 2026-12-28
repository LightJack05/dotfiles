import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.config
import qs.life
import qs.services

// Slides in from the right: quick settings above the notifications.
PanelWindow {
    id: window

    readonly property bool open: Notifs.panelOpen
    readonly property bool covered: Monitors.covered(screen)
    readonly property int topEdge: covered || !Visibility.shown ? 0 : Theme.barHeight
    readonly property int base: covered || !Visibility.shown ? 0 : Theme.border
    readonly property int boxWidth: 390

    readonly property real depth: reveal.value

    onOpenChanged: {
        if (open) {
            if (!visible)
                screen = Quickshell.screens.find(s => s.name === Monitors.focused) ?? Quickshell.screens[0];
            keys.forceActiveFocus();
        }
    }

    Reveal {
        id: reveal
        target: window.open ? window.boxWidth : 0
        settle: 340
    }

    visible: open || depth > 0
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "quickshell"
    WlrLayershell.layer: WlrLayer.Overlay
    // Until it is gone, not only while open: when a visible layer gives up the
    // keyboard, Hyprland goes back to the last window, whatever workspace it is on.
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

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
        onClicked: Notifs.panelOpen = false
        Keys.onEscapePressed: Notifs.panelOpen = false
    }

    CornerBump {
        anchors.fill: parent
        screen: window.screen
        topEdge: window.topEdge
        base: window.base
        boxWidth: window.depth
        wobble: reveal.wobble
        full: true
    }

    Item {
        id: box

        x: parent.width - window.base - window.depth
        y: window.topEdge
        width: window.boxWidth
        height: parent.height - window.topEdge - window.base

        // Clicks on the panel don't close it.
        MouseArea {
            anchors.fill: parent
        }

        QuickSettings {
            id: tiles
            x: Theme.padding
            y: Theme.padding
            width: parent.width - 2 * Theme.padding
            playful: true
        }

        Header {
            id: header
            anchors.top: tiles.bottom
            anchors.topMargin: 16
            x: Theme.padding
            width: tiles.width
            text: "Notifications"

            IconButton {
                visible: Notifs.all.length > 0
                code: 0xf05e9
                onClicked: Notifs.clear()
            }
        }

        ListView {
            id: list

            anchors.top: header.bottom
            anchors.topMargin: 8
            anchors.bottom: parent.bottom
            // Pip lives below.
            anchors.bottomMargin: Life.pip ? 72 : Theme.padding
            x: Theme.padding
            width: tiles.width
            clip: true
            spacing: 8
            boundsBehavior: Flickable.StopAtBounds

            model: ScriptModel {
                values: window.visible ? Notifs.all : []
            }

            delegate: Card {
                required property var modelData

                width: ListView.view.width
                notif: modelData
                // The list misses height changes during its transitions.
                onHeightChanged: Qt.callLater(list.forceLayout)
                bodyLines: 6
            }

            remove: Transition {
                NumberAnimation { property: "x"; to: 120; duration: Theme.closeDuration; easing.type: Easing.OutCubic }
                NumberAnimation { property: "opacity"; to: 0; duration: Theme.closeDuration }
            }
            displaced: Transition {
                NumberAnimation { property: "y"; duration: Theme.openDuration; easing.type: Easing.OutBack; easing.overshoot: Theme.overshoot }
            }
        }

        PipGuest {
            id: pip

            property int before: 0

            x: parent.width / 2
            y: parent.height
            here: window.open
            topic: "mail"
            sleepy: Notifs.dnd

            Connections {
                target: Notifs

                function onAllChanged(): void {
                    const now = Notifs.all.length;
                    if (now === 0 && pip.before > 0) {
                        pip.react("happy", 2600, PipLines.pick("cleared"));
                        pip.puppet.confetti();
                    } else if (now > pip.before) {
                        pip.react("surprised", 1500, "");
                    }
                    pip.before = now;
                }
            }
        }

        Column {
            visible: Notifs.all.length === 0
            anchors.centerIn: list
            spacing: 8

            Icon {
                anchors.horizontalCenter: parent.horizontalCenter
                code: 0xf009c
                font.pixelSize: 34
                color: Theme.textDim
            }
            Label {
                text: "Nothing new"
                color: Theme.textDim
            }
        }
    }
}
