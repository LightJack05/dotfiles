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

    // Which way the focus went: 1 is right, -1 left
    signal landed(direction: int)
    property int before: -1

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
                rest = restBefore = targetRight - targetLeft;
                root.before = root.activeEntry.modelData.id;
                return;
            }
            rest = Math.max(restBefore, targetRight - targetLeft);
            const forward = targetLeft + targetRight > leftEdge + rightEdge;
            leftAnimation.duration = forward ? Theme.trailDuration : Theme.leadDuration;
            rightAnimation.duration = forward ? Theme.leadDuration : Theme.trailDuration;
            leftAnimation.easing.type = forward ? Easing.BezierSpline : Easing.OutBack;
            rightAnimation.easing.type = forward ? Easing.OutBack : Easing.BezierSpline;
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
        // Like rubber: flat while it is stretched, and plump for a moment when it
        // snaps together.
        property real plump: 0
        // Its width at rest, before and after the move. Wider than both is stretched.
        property real restBefore: 0
        property real rest: 0
        height: (root.height - 8) * (Life.playful && width > 0 ? Math.max(0.7, Math.min(1, Math.sqrt(rest / width))) * (1 + 0.2 * plump) : 1)
        radius: Theme.radiusSmall
        color: Theme.accent

        // Its front edge bumps into what is ahead.
        Timer {
            id: landing
            interval: Theme.leadDuration / 2
            onTriggered: {
                highlight.restBefore = highlight.targetRight - highlight.targetLeft;
                const id = root.activeEntry?.modelData.id ?? 0;
                // Also moves when a name or the list changes.
                if (id === root.before)
                    return;
                if (Life.playful) {
                    snap.restart();
                    root.landed(id > root.before ? 1 : -1);
                }
                root.before = id;
            }
        }

        SequentialAnimation {
            id: snap
            // Until the back edge arrives
            PauseAnimation { duration: 60 }
            NumberAnimation { target: highlight; property: "plump"; to: 1; duration: 90; easing.type: Easing.OutQuad }
            NumberAnimation { target: highlight; property: "plump"; to: 0; duration: 260; easing.type: Easing.InOutQuad }
        }

        NumberAnimation {
            id: leftAnimation
            target: highlight
            property: "leftEdge"
            easing.overshoot: Theme.overshoot
            easing.bezierCurve: Theme.trailCurve
        }
        NumberAnimation {
            id: rightAnimation
            target: highlight
            property: "rightEdge"
            easing.overshoot: Theme.overshoot
            easing.bezierCurve: Theme.trailCurve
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
                required property int index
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

                // Nudged along when the highlight comes their way, one after the
                // other and each a bit less. What it left behind stays put.
                transform: Translate { id: shove }
                SequentialAnimation {
                    id: nudge

                    property int rank: 0
                    property int direction: 1

                    PauseAnimation { duration: 70 * nudge.rank }
                    NumberAnimation {
                        target: shove
                        property: "x"
                        // The active one only leans over inside the highlight.
                        to: nudge.direction * (nudge.rank === 0 ? 4 : 10 * Math.pow(0.65, nudge.rank - 1))
                        duration: 180
                        easing.type: Easing.OutCubic
                    }
                    NumberAnimation { target: shove; property: "x"; to: 0; duration: 520; easing.type: Easing.InOutBack; easing.overshoot: 1.2 }
                }
                Connections {
                    target: root

                    function onLanded(direction: int): void {
                        const rank = (entry.index - (root.activeEntry?.index ?? 0)) * direction;
                        if (rank < 0)
                            return;
                        nudge.rank = rank;
                        nudge.direction = direction;
                        nudge.restart();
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
