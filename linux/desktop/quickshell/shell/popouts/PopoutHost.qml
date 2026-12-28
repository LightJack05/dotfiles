import QtQuick
import qs.components
import qs.config
import qs.frame

// Sizes and places the open popout. FrameShape draws its background.
//
// The two sides move on their own, so switching popouts turns one shape into
// the other. A side attached to the border aims one radius past it; on the way
// there FrameShape first closes the gap and then rounds the new corner.
Item {
    id: root

    required property PopoutState popouts
    required property real screenWidth

    property PopoutContent front: first
    readonly property real contentWidth: (front.item?.implicitWidth ?? 0) + 2 * Theme.padding
    readonly property real contentHeight: (front.item?.implicitHeight ?? 0) + 2 * Theme.padding

    readonly property real minX: Theme.border
    readonly property real maxX: screenWidth - Theme.border

    readonly property real moduleCenter: popouts.center
    readonly property bool attachLeft: moduleCenter - contentWidth / 2 < minX + 2 * Theme.radius
    readonly property bool attachRight: moduleCenter + contentWidth / 2 > maxX - 2 * Theme.radius

    readonly property real targetLeft: attachLeft ? minX - Theme.radius : attachRight ? maxX - contentWidth : moduleCenter - contentWidth / 2
    readonly property real targetRight: attachRight ? maxX + Theme.radius : attachLeft ? minX + contentWidth : moduleCenter + contentWidth / 2

    // Glide while visible, but appear in place when opening.
    property bool glide: false
    // Switched popouts since opening: keep the content still below the bar.
    // Otherwise it slides out of the bar and back into it.
    property bool switched: false

    // Also past the border, for FrameShape.
    property real leftEdge: targetLeft
    property real rightEdge: targetRight
    readonly property real depth: reveal.value
    readonly property real wobble: reveal.wobble

    x: Math.max(minX, leftEdge)
    width: Math.max(0, Math.min(maxX, rightEdge) - x)
    height: Math.max(0, depth)
    clip: true
    visible: height > 0

    function sync(): void {
        if (!popouts.open) {
            switched = false;
            return;
        }
        if (front.key === popouts.key)
            return;
        const back = front;
        const next = front === first ? second : first;
        switched = visible;
        // Load anew, also when it still holds the same kind of popout.
        next.name = "";
        next.key = popouts.key;
        next.payload = popouts.payload;
        next.name = popouts.current;
        front = next;
        next.waits = switched;
        next.shown = true;
        back.shown = false;
        // Turning into another one
        if (switched)
            reveal.shake(0.7);
    }

    onVisibleChanged: {
        glide = visible;
        if (!visible) {
            // Start fresh next time.
            first.shown = second.shown = false;
            first.name = second.name = "";
            first.key = second.key = "";
        }
    }

    Connections {
        target: root.popouts

        function onOpenChanged(): void { root.sync(); }
        function onKeyChanged(): void { root.sync(); }
    }

    Behavior on leftEdge {
        enabled: root.glide
        NumberAnimation { duration: Theme.morphDuration; easing.type: Easing.OutBack; easing.overshoot: Theme.overshoot }
    }
    Behavior on rightEdge {
        enabled: root.glide
        NumberAnimation { duration: Theme.morphDuration; easing.type: Easing.OutBack; easing.overshoot: Theme.overshoot }
    }
    Reveal {
        id: reveal
        target: root.popouts.open ? root.contentHeight : 0
        openDuration: root.switched ? Theme.morphDuration : Theme.openDuration
    }

    HoverHandler {
        onHoveredChanged: root.popouts.popoutHovered = hovered
    }

    PopoutContent {
        id: first
        popouts: root.popouts
        x: (root.width - width) / 2
        y: root.switched ? Theme.padding : root.height - height - Theme.padding
    }

    PopoutContent {
        id: second
        popouts: root.popouts
        x: (root.width - width) / 2
        y: root.switched ? Theme.padding : root.height - height - Theme.padding
    }
}
