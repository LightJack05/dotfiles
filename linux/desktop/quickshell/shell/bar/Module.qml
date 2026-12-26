import QtQuick
import qs.config
import qs.frame

// One bar entry: hover highlight, clicks, scrolling and an optional popout.
Item {
    id: root

    property PopoutState popouts
    // File name in popouts/, without the extension.
    property string popout: ""
    default property alias content: row.data

    signal clicked
    // One mouse wheel notch is 1; touchpads send fractions.
    signal scrolled(steps: real)

    readonly property bool active: popout !== "" && (popouts?.open ?? false) && popouts.current === popout

    implicitWidth: row.implicitWidth + 18
    height: parent?.height ?? 0

    Component.onCompleted: {
        if (popout)
            popouts.register(root);
    }

    Rectangle {
        anchors.fill: parent
        anchors.topMargin: 4
        anchors.bottomMargin: 4
        radius: Theme.radiusSmall
        color: root.active || hover.hovered ? Theme.hover : "transparent"

        Behavior on color {
            ColorAnimation { duration: Theme.quick }
        }
    }

    Row {
        id: row
        anchors.centerIn: parent
        height: parent.height
        spacing: 6
        scale: tap.pressed ? 0.9 : 1

        Behavior on scale {
            NumberAnimation { duration: Theme.quick; easing.type: Easing.OutBack; easing.overshoot: 3 }
        }
    }

    HoverHandler {
        id: hover
        onHoveredChanged: {
            if (root.popout)
                root.popouts.hover(root, hovered);
        }
    }

    TapHandler {
        id: tap
        onTapped: {
            if (root.popout)
                root.popouts.toggle(root);
            root.clicked();
        }
    }

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => root.scrolled(event.angleDelta.y / 120)
    }
}
