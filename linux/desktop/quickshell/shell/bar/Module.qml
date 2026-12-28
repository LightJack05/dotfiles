import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.frame
import qs.services

// One bar entry: hover highlight, clicks, scrolling and an optional popout.
Item {
    id: root

    property PopoutState popouts
    // File name in popouts/, without the extension.
    property string popout: ""
    readonly property string popoutKey: popout
    readonly property var payload: null
    // Bleeds into the background from the left.
    property color tint: "transparent"
    default property alias content: row.data

    signal clicked
    signal rightClicked
    // One mouse wheel notch is 1; touchpads send fractions.
    signal scrolled(steps: real)

    readonly property bool active: popout !== "" && (popouts?.open ?? false) && popouts.current === popout

    implicitWidth: row.implicitWidth + 18
    height: parent?.height ?? 0

    Component.onCompleted: {
        if (popout)
            popouts.register(root);
    }
    onVisibleChanged: {
        if (!visible && popout)
            popouts.forget(root);
    }

    Rectangle {
        anchors.fill: parent
        anchors.topMargin: 4
        anchors.bottomMargin: 4
        radius: Theme.radiusSmall
        visible: root.tint.a > 0
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Qt.alpha(root.tint, 0.45) }
            GradientStop { position: 1; color: Qt.alpha(root.tint, 0.08) }
        }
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

        // A little hop when the pointer arrives
        transform: Hop { id: hop }

        Behavior on scale {
            NumberAnimation { duration: Theme.quick; easing.type: Easing.OutBack; easing.overshoot: 3 }
        }
    }

    // The light starts in the middle of the bar, and everything hops as it passes.
    Connections {
        target: Life

        function onPulse(): void {
            const half = (root.QsWindow.window?.width ?? 0) / 2;
            if (half > 0)
                hop.play(545 * Math.sqrt(Math.abs(root.mapToItem(null, root.width / 2, 0).x - half) / half));
        }
    }

    HoverHandler {
        id: hover
        onHoveredChanged: {
            if (hovered && Life.playful)
                hop.play();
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

    TapHandler {
        acceptedButtons: Qt.RightButton
        onTapped: root.rightClicked()
    }

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => root.scrolled(event.angleDelta.y / 120)
    }
}
