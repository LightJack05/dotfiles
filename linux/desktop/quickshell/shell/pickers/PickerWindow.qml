import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.config
import qs.life
import qs.services

// Launcher, clipboard history and emoji picker: a search field above a list.
// Takes the keyboard while open; a click next to it closes it.
PanelWindow {
    id: window

    // Stays set while closing.
    property string current: ""
    readonly property bool open: Pickers.open !== "" && Pickers.open === current

    readonly property Item picker: loader.item
    // center, bottom, left or right
    readonly property string edge: picker?.edge ?? "center"
    readonly property bool sideways: edge === "left" || edge === "right"
    readonly property real boxWidth: (picker?.implicitWidth ?? 0) + 2 * Theme.padding
    property real boxHeight: field.height + 10 + (picker?.implicitHeight ?? 0) + 2 * Theme.padding

    readonly property int base: Monitors.covered(screen) ? 0 : Theme.border

    // 0 is closed, 1 is open.
    readonly property real progress: reveal.value
    property real wanted: 0

    function sync(): void {
        // Let one picker leave before the next one comes.
        if (Pickers.open && progress === 0 && current !== Pickers.open) {
            field.text = "";
            screen = Quickshell.screens.find(s => s.name === Monitors.focused) ?? Quickshell.screens[0];
            current = Pickers.open;
        }
        wanted = open ? 1 : 0;
        if (open)
            field.forceActiveFocus();
    }

    Connections {
        target: Pickers

        function onOpenChanged(): void { window.sync(); }
    }

    onProgressChanged: {
        if (progress === 0 && !open) {
            current = "";
            sync();
        }
    }

    Reveal {
        id: reveal
        target: window.wanted
        settle: 340
    }

    // Follows the number of results.
    Behavior on boxHeight {
        enabled: window.progress === 1
        NumberAnimation { duration: Theme.openDuration; easing.type: Easing.OutBack; easing.overshoot: Theme.overshoot }
    }

    visible: current !== ""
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
        anchors.fill: parent
        onClicked: Pickers.open = ""
    }

    Bump {
        anchors.fill: parent
        screen: window.screen
        visible: window.edge !== "center"
        edge: window.sideways ? window.edge : "bottom"
        base: window.base
        center: window.sideways ? height / 2 : width / 2
        length: window.sideways ? window.boxHeight : window.boxWidth
        depth: window.progress * (window.sideways ? window.boxWidth : window.boxHeight)
        wobble: reveal.wobble
    }

    Item {
        id: box

        width: window.boxWidth
        height: window.boxHeight
        x: window.edge === "right" ? parent.width - window.base - width * window.progress : window.edge === "left" ? window.base - width * (1 - window.progress) : (parent.width - width) / 2
        y: {
            if (window.edge === "bottom")
                return parent.height - window.base - height * window.progress;
            if (window.sideways)
                return (parent.height - height) / 2;
            // Keep the field in place while the list below changes.
            return parent.height * 0.26;
        }
        scale: window.edge === "center" ? 0.85 + 0.15 * window.progress : 1
        // The one in the middle has no edge to hang on to, so all of it gives.
        transform: Scale {
            origin.x: box.width / 2
            origin.y: box.height / 2
            xScale: window.edge === "center" ? 1 + 0.014 * reveal.wobble : 1
            yScale: 2 - xScale
        }
        opacity: window.edge === "center" ? Math.min(1, window.progress * 1.5) : 1

        Rectangle {
            anchors.fill: parent
            visible: window.edge === "center"
            radius: Theme.radius + 4
            color: Theme.frame
            border.width: 1
            border.color: Theme.outline
        }

        // Clicks on the box don't close it.
        MouseArea {
            anchors.fill: parent
        }

        PipGuest {
            id: pip

            readonly property bool lost: window.open && field.text !== "" && (window.picker?.lost ?? false)

            x: parent.width - 84
            here: window.open
            topic: window.picker?.topic ?? ""
            mirror: lost ? "dizzy" : window.picker?.mood ?? ""
            roomAfter: 84
            onLostChanged: {
                if (lost)
                    react("dizzy", 1500, PipLines.pick("lost"));
                else
                    puppet.hush();
            }
        }

        Item {
            anchors.fill: parent
            anchors.margins: Theme.padding
            clip: true

            SearchField {
                id: field
                width: parent.width
                icon: window.picker?.icon ?? 0xf0349
                placeholder: window.picker?.placeholder ?? ""

                onTextChanged: if (window.picker) window.picker.query = text
                onMoved: (dx, dy) => window.picker?.move(dx, dy)
                onAccepted: window.picker?.accept()
                onRemoved: window.picker?.remove()
                onCancelled: Pickers.open = ""
                horizontal: window.picker?.horizontal ?? false
            }

            Loader {
                id: loader
                y: field.height + 10
                source: window.current ? `${window.current}.qml` : ""
            }
        }
    }
}
