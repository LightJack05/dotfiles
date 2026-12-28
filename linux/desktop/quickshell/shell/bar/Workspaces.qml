import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.components
import qs.config
import qs.frame
import qs.services

// The special workspaces behind the logo of the distribution, then the others.
Item {
    id: root

    required property ShellScreen screen
    required property PopoutState popouts
    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(screen)

    // Name of the special workspace in front, or nothing
    readonly property string special: Specials.bare(Monitors.special(screen))
    // The active normal workspace, also below a special one
    property Item normalEntry: null
    readonly property Item activeEntry: special ? logo : normalEntry

    // Which way the focus went: 1 is right, -1 left
    signal landed(direction: int)
    property int before: -1

    implicitWidth: row.x + row.width

    // One highlight for all workspaces. Its front edge moves ahead of its back
    // edge, so it stretches over to the next workspace and snaps together.
    Rectangle {
        id: highlight

        // Where things will be once the logo has its new width
        readonly property real targetLeft: root.special ? 0 : logo.fullWidth + row.spacing + (root.normalEntry?.x ?? 0)
        readonly property real targetRight: targetLeft + (root.special ? logo.fullWidth : root.normalEntry?.width ?? 0)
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
                root.before = root.activeEntry.order;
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
                const id = root.activeEntry?.order ?? 0;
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

    // The logo, or the name of the special workspace in front
    Item {
        id: logo

        // Left of everything
        readonly property int order: -1000000
        readonly property int index: -1
        readonly property bool active: root.special !== ""
        readonly property real fullWidth: active ? name.implicitWidth + 24 : 36
        // Stays while it fades out.
        property string shown: ""

        readonly property string popout: "Specials"
        readonly property string popoutKey: popout
        readonly property var payload: null

        Component.onCompleted: root.popouts.register(logo)

        width: fullWidth
        height: parent.height

        Behavior on width {
            NumberAnimation { duration: Theme.leadDuration; easing.type: Easing.OutCubic }
        }

        Rectangle {
            anchors.fill: parent
            anchors.topMargin: 4
            anchors.bottomMargin: 4
            radius: Theme.radiusSmall
            color: !logo.active && (logoHover.hovered || root.popouts.open && root.popouts.key === logo.popoutKey) ? Theme.hover : "transparent"

            Behavior on color {
                ColorAnimation { duration: Theme.quick }
            }
        }

        Item {
            anchors.fill: parent
            scale: logoTap.pressed ? 0.9 : 1
            transform: Shove { id: logoShove }

            Behavior on scale {
                NumberAnimation { duration: Theme.quick; easing.type: Easing.OutBack; easing.overshoot: 3 }
            }

            Icon {
                anchors.centerIn: parent
                code: Distro.logo
                font.pixelSize: 17
                color: Theme.accent
                opacity: logo.active ? 0 : 1

                Behavior on opacity {
                    NumberAnimation { duration: Theme.quick }
                }
            }
            Label {
                id: name
                anchors.centerIn: parent
                text: Specials.title(root.special || logo.shown)
                color: Theme.accentText
                opacity: logo.active ? 1 : 0

                Behavior on opacity {
                    NumberAnimation { duration: Theme.quick }
                }
            }
        }

        Connections {
            target: root

            function onSpecialChanged(): void {
                if (root.special)
                    logo.shown = root.special;
            }
            function onLanded(direction: int): void {
                if (logo.active)
                    logoShove.push(0, direction);
            }
        }

        HoverHandler {
            id: logoHover
            onHoveredChanged: root.popouts.hover(logo, hovered)
        }
        TapHandler {
            id: logoTap
            onTapped: root.popouts.toggle(logo)
        }
    }

    Row {
        id: row
        x: logo.width + spacing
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
                readonly property int order: modelData.id
                readonly property bool active: modelData.active
                readonly property bool highlighted: active && !root.special

                readonly property string popout: "Workspace"
                readonly property string popoutKey: `Workspace:${modelData.id}`
                readonly property var payload: modelData

                function claim(): void {
                    if (active)
                        root.normalEntry = entry;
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
                    color: entry.highlighted ? "transparent" : entry.modelData.urgent ? Theme.red : hover.hovered ? Theme.hover : entry.active ? Theme.raised : "transparent"

                    Behavior on color {
                        ColorAnimation { duration: Theme.quick }
                    }
                }

                transform: Shove { id: shove }
                Connections {
                    target: root

                    function onLanded(direction: int): void {
                        const rank = (entry.index - (root.activeEntry?.index ?? 0)) * direction;
                        // What it left behind stays put.
                        if (rank >= 0)
                            shove.push(rank, direction);
                    }
                }

                Label {
                    id: label
                    anchors.centerIn: parent
                    text: entry.modelData.name
                    color: entry.highlighted || entry.modelData.urgent ? Theme.accentText : Theme.text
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
                        // It would stay in front.
                        if (root.special)
                            Specials.toggle(root.special);
                        if (entry.active)
                            return;
                        const workspace = entry.modelData;
                        const selector = workspace.id > 0 ? workspace.id : JSON.stringify(`name:${workspace.name}`);
                        Hyprland.dispatch(`hl.dsp.focus({ workspace = ${selector} })`);
                    }
                }
            }
        }
    }
}
