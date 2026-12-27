import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.components
import qs.config
import qs.services

// New notifications, growing out of the top right corner for a moment.
PanelWindow {
    id: window

    readonly property var toasts: Notifs.toasts
    readonly property bool covered: Hyprland.monitorFor(screen)?.activeWorkspace?.hasFullscreen ?? false
    readonly property int topEdge: covered || !Visibility.shown ? 0 : Theme.barHeight
    readonly property int base: covered || !Visibility.shown ? 0 : Theme.border

    readonly property int cardWidth: 340
    property real boxHeight: toasts.length ? list.contentHeight + 2 * Theme.padding : 0

    // Appear where the user is, then stay there.
    onToastsChanged: {
        if (toasts.length && !visible)
            screen = Quickshell.screens.find(s => s.name === Monitors.focused) ?? Quickshell.screens[0];
    }

    Behavior on boxHeight {
        NumberAnimation {
            duration: window.toasts.length ? Theme.openDuration : Theme.closeDuration
            easing.type: window.toasts.length ? Easing.OutBack : Easing.OutCubic
            easing.overshoot: Theme.overshoot
        }
    }

    visible: toasts.length > 0 || boxHeight > 0
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    mask: Region { item: box }
    WlrLayershell.namespace: "quickshell"
    WlrLayershell.layer: WlrLayer.Overlay
    implicitWidth: cardWidth + 2 * Theme.padding + Theme.border + Theme.radius + 2

    anchors {
        top: true
        bottom: true
        right: true
    }

    CornerBump {
        anchors.fill: parent
        topEdge: window.topEdge
        base: window.base
        boxWidth: box.width
        boxHeight: window.boxHeight
    }

    Item {
        id: box

        x: parent.width - window.base - width
        y: window.topEdge
        width: window.cardWidth + 2 * Theme.padding
        height: Math.max(0, Math.min(window.boxHeight, parent.height - window.topEdge - 40))
        clip: true

        ListView {
            id: list

            x: Theme.padding
            y: Theme.padding
            width: window.cardWidth
            // All cards exist, however far the box has grown.
            height: window.height
            interactive: false
            spacing: 8

            model: ScriptModel {
                values: window.toasts
            }

            delegate: Card {
                required property var modelData

                width: ListView.view.width
                notif: modelData
                // The list misses height changes during its transitions.
                onHeightChanged: Qt.callLater(list.forceLayout)
                onHoveredChanged: {
                    if (modelData)
                        modelData.held = hovered;
                }
            }

            add: Transition {
                NumberAnimation { property: "x"; from: 80; to: 0; duration: Theme.openDuration; easing.type: Easing.OutBack; easing.overshoot: Theme.overshoot }
                NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.openDuration }
            }
            remove: Transition {
                NumberAnimation { property: "x"; to: 80; duration: Theme.closeDuration; easing.type: Easing.OutCubic }
                NumberAnimation { property: "opacity"; to: 0; duration: Theme.closeDuration }
            }
            displaced: Transition {
                NumberAnimation { properties: "x,y"; duration: Theme.openDuration; easing.type: Easing.OutBack; easing.overshoot: Theme.overshoot }
                NumberAnimation { property: "opacity"; to: 1; duration: Theme.quick }
            }
        }
    }
}
