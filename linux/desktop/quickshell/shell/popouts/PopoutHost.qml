import QtQuick
import qs.config
import qs.frame

// Sizes and places the open popout. FrameShape draws its background.
Item {
    id: root

    required property PopoutState popouts
    required property real screenWidth

    readonly property real contentWidth: (loader.item?.implicitWidth ?? 0) + 2 * Theme.padding
    readonly property real contentHeight: (loader.item?.implicitHeight ?? 0) + 2 * Theme.padding

    readonly property real minX: Theme.border
    readonly property real maxX: screenWidth - Theme.border

    // Centered below its module. Within two radii of the border it snaps to it.
    readonly property real targetX: {
        const module = popouts.anchor;
        if (!module)
            return 0;
        const center = module.mapToItem(null, module.width / 2, 0).x;
        const wanted = center - contentWidth / 2;
        if (wanted < minX + 2 * Theme.radius)
            return minX;
        if (wanted + contentWidth > maxX - 2 * Theme.radius)
            return maxX - contentWidth;
        return wanted;
    }

    // Slide and resize when switching, but appear in place when opening.
    property bool morph: false

    property real center: targetX + contentWidth / 2
    property real animatedWidth: contentWidth
    property real depth: popouts.open ? contentHeight : 0

    readonly property bool flushRight: targetX + contentWidth >= maxX - 0.5
    readonly property bool flushLeft: targetX <= minX + 0.5

    x: flushRight ? maxX - width : flushLeft ? minX : center - width / 2
    width: animatedWidth
    height: Math.max(0, depth)
    clip: true
    visible: height > 0

    onVisibleChanged: morph = visible

    Behavior on center {
        enabled: root.morph
        NumberAnimation { duration: Theme.openDuration; easing.type: Easing.OutBack; easing.overshoot: Theme.overshoot }
    }
    Behavior on animatedWidth {
        enabled: root.morph
        NumberAnimation { duration: Theme.openDuration; easing.type: Easing.OutBack; easing.overshoot: Theme.overshoot }
    }
    Behavior on depth {
        NumberAnimation {
            duration: root.popouts.open ? Theme.openDuration : Theme.closeDuration
            easing.type: root.popouts.open ? Easing.OutBack : Easing.OutCubic
            easing.overshoot: Theme.overshoot
        }
    }

    HoverHandler {
        onHoveredChanged: root.popouts.popoutHovered = hovered
    }

    Loader {
        id: loader

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Theme.padding

        source: root.popouts.current ? `${root.popouts.current}.qml` : ""
        onLoaded: fade.restart()

        NumberAnimation {
            id: fade
            target: loader
            property: "opacity"
            from: 0
            to: 1
            duration: Theme.openDuration
            easing.type: Easing.OutCubic
        }
    }
}
