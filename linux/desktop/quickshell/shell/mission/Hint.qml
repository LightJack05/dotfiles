import QtQuick

// Shows a text next to the pointer while it is on the parent. The text may
// change meanwhile.
Item {
    id: root

    property string text
    readonly property alias hovered: hover.hovered
    readonly property alias point: hover.point

    anchors.fill: parent

    onTextChanged: {
        if (Tips.owner === root)
            Tips.text = text;
    }
    // Covered cards are disabled, but the pointer never leaves them.
    onEnabledChanged: {
        if (!enabled && Tips.owner === root)
            Tips.owner = null;
    }
    Component.onDestruction: {
        if (Tips.owner === root)
            Tips.owner = null;
    }

    HoverHandler {
        id: hover
        onHoveredChanged: {
            if (hovered && root.enabled) {
                Tips.owner = root;
                Tips.text = root.text;
            } else if (Tips.owner === root) {
                Tips.owner = null;
            }
        }
        onPointChanged: {
            if (!hovered || !root.enabled)
                return;
            Tips.position = point.scenePosition;
            if (!Tips.owner) {
                Tips.owner = root;
                Tips.text = root.text;
            }
        }
    }
}
