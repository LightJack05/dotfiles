import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.components
import qs.config
import qs.frame
import qs.services

Item {
    id: root

    required property ShellScreen screen
    required property PopoutState popouts
    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(screen)

    property Item activeEntry: null

    signal landed

    implicitWidth: row.width

    // One highlight for all workspaces. Its front edge moves ahead of its back
    // edge, so it stretches over to the next workspace and snaps together.
    Rectangle {
        id: highlight

        readonly property real targetLeft: root.activeEntry?.x ?? 0
        readonly property real targetRight: targetLeft + (root.activeEntry?.width ?? 0)
        property real leftEdge
        property real rightEdge
        property bool placed: false

        function move(): void {
            if (!root.activeEntry)
                return;
            if (!placed) {
                leftEdge = targetLeft;
                rightEdge = targetRight;
                placed = true;
                return;
            }
            const forward = targetLeft + targetRight > leftEdge + rightEdge;
            leftAnimation.duration = forward ? Theme.trailDuration : Theme.leadDuration;
            rightAnimation.duration = forward ? Theme.leadDuration : Theme.trailDuration;
            // Bound targets would still be the old ones here.
            leftAnimation.to = targetLeft;
            rightAnimation.to = targetRight;
            leftAnimation.restart();
            rightAnimation.restart();
            landing.restart();
        }

        onTargetLeftChanged: move()
        onTargetRightChanged: move()

        visible: root.activeEntry !== null
        x: leftEdge
        anchors.verticalCenter: parent.verticalCenter
        width: Math.max(0, rightEdge - leftEdge)
        // Like jelly: thinner while it is stretched, thicker when squeezed.
        height: (root.height - 8) * (Life.playful && width > 0 ? Math.max(0.6, Math.min(1.12, Math.sqrt((targetRight - targetLeft) / width))) : 1)
        radius: Theme.radiusSmall
        color: Theme.accent

        // Bumps into its neighbours when it lands.
        Timer {
            id: landing
            interval: Theme.leadDuration - 40
            onTriggered: {
                if (Life.playful)
                    root.landed();
            }
        }

        NumberAnimation {
            id: leftAnimation
            target: highlight
            property: "leftEdge"
            easing.type: Easing.OutBack
            easing.overshoot: Theme.overshoot
        }
        NumberAnimation {
            id: rightAnimation
            target: highlight
            property: "rightEdge"
            easing.type: Easing.OutBack
            easing.overshoot: Theme.overshoot
        }
    }

    Row {
        id: row
        height: parent.height
        spacing: 2

        Repeater {
            model: ScriptModel {
                values: Hyprland.workspaces.values.filter(w => w.monitor === root.monitor && !w.name.startsWith("special:"))
            }

            Item {
                id: entry

                required property HyprlandWorkspace modelData
                readonly property bool active: modelData.active

                readonly property string popout: "Workspace"
                readonly property string popoutKey: `Workspace:${modelData.id}`
                readonly property var payload: modelData

                function claim(): void {
                    if (active)
                        root.activeEntry = entry;
                }

                onActiveChanged: claim()
                Component.onCompleted: claim()
                Component.onDestruction: root.popouts.forget(entry)

                width: label.implicitWidth + 24
                height: root.height

                Rectangle {
                    anchors.fill: parent
                    anchors.topMargin: 4
                    anchors.bottomMargin: 4
                    radius: Theme.radiusSmall
                    color: entry.active ? "transparent" : entry.modelData.urgent ? Theme.red : hover.hovered ? Theme.hover : "transparent"

                    Behavior on color {
                        ColorAnimation { duration: Theme.quick }
                    }
                }

                // Pushed away, less the further it is.
                transform: Translate { id: push }
                SequentialAnimation {
                    id: bumped
                    property real distance: 0
                    PauseAnimation { duration: Math.min(120, Math.abs(bumped.distance) / 3) }
                    NumberAnimation { target: push; property: "x"; to: 420 / bumped.distance; duration: 70; easing.type: Easing.OutQuad }
                    NumberAnimation { target: push; property: "x"; to: 0; duration: 520; easing.type: Easing.OutElastic; easing.period: 0.45 }
                }
                Connections {
                    target: root

                    function onLanded(): void {
                        const active = root.activeEntry;
                        if (!active || active === entry)
                            return;
                        bumped.distance = entry.x + entry.width / 2 - active.x - active.width / 2;
                        if (bumped.distance !== 0)
                            bumped.restart();
                    }
                }

                Label {
                    id: label
                    anchors.centerIn: parent
                    text: entry.modelData.name
                    color: entry.active || entry.modelData.urgent ? Theme.accentText : Theme.text
                    scale: tap.pressed ? 0.9 : 1

                    Behavior on scale {
                        NumberAnimation { duration: Theme.quick; easing.type: Easing.OutBack; easing.overshoot: 3 }
                    }
                }

                HoverHandler {
                    id: hover
                    onHoveredChanged: root.popouts.hover(entry, hovered)
                }

                TapHandler {
                    id: tap
                    // modelData.activate() still sends the pre-Lua syntax.
                    onTapped: {
                        const workspace = entry.modelData;
                        const selector = workspace.id > 0 ? workspace.id : JSON.stringify(`name:${workspace.name}`);
                        Hyprland.dispatch(`hl.dsp.focus({ workspace = ${selector} })`);
                    }
                }
            }
        }
    }
}
