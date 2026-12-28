import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.config
import qs.services

// Pip lives in the bottom border and peeks out now and then. It looks around,
// nods to music, is startled by important news, gets tired at night, and can be
// poked.
PanelWindow {
    id: window

    // Middle of Pip along the border
    property real spot: 300
    // How far it is out, from 0 to 1
    property real rise: 0
    // Where it looks, from -1 to 1
    property real look: 0
    // 1 is wide open, 0 closed
    property real lids: 1
    property real hop: 0

    // The side it looks to first
    property int side: 1
    property bool startled: false
    readonly property bool dancing: Players.playing && !startled
    readonly property bool sleepy: {
        const hour = new Date(clock.date).getHours();
        return (hour >= 23 || hour < 6) && !dancing && !startled;
    }

    readonly property bool allowed: Life.pip && Visibility.shown && !Monitors.covered(screen)

    function visit(where: real): void {
        if (!allowed || visible)
            return;
        screen = Quickshell.screens.find(s => s.name === Monitors.focused) ?? Quickshell.screens[0];
        spot = where * screen.width;
        side = Math.random() < 0.5 ? -1 : 1;
        life.restart();
    }

    SystemClock {
        id: clock
        precision: SystemClock.Hours
        enabled: window.visible
    }

    // Comes when it likes, more often if there is nothing to disturb.
    Timer {
        running: Life.pip
        interval: 20000
        repeat: true
        onTriggered: {
            const calm = Monitors.empty(window.screen);
            interval = (calm ? 25000 : 70000) + Math.random() * (calm ? 45000 : 110000);
            // Not in the middle, where the volume shows up.
            const place = Math.random();
            window.visit(place < 0.5 ? 0.07 + place * 0.54 : 0.66 + (place - 0.5) * 0.54);
        }
    }

    Connections {
        target: Life

        function onStartle(): void {
            if (window.visible || !window.allowed)
                return;
            window.startled = true;
            // Close to where the notifications are
            window.visit(0.88);
        }
    }

    SequentialAnimation {
        id: life

        PropertyAction { target: window; property: "lids"; value: window.sleepy ? 0.45 : 1 }
        PropertyAction { target: window; property: "look"; value: 0 }
        NumberAnimation { target: window; property: "rise"; to: 1; duration: window.startled ? 180 : 420; easing.type: Easing.OutBack; easing.overshoot: window.startled ? 4 : 2 }
        PauseAnimation { duration: 500 }
        // Around to one side, a blink, and to the other
        NumberAnimation { target: window; property: "look"; to: window.side; duration: 260; easing.type: Easing.InOutQuad }
        PauseAnimation { duration: 650 }
        NumberAnimation { target: window; property: "lids"; to: 0; duration: 70 }
        NumberAnimation { target: window; property: "lids"; to: window.sleepy ? 0.45 : 1; duration: 110 }
        PauseAnimation { duration: 250 }
        NumberAnimation { target: window; property: "look"; to: -window.side; duration: 340; easing.type: Easing.InOutQuad }
        PauseAnimation { duration: 700 }
        NumberAnimation { target: window; property: "look"; to: 0; duration: 200; easing.type: Easing.InOutQuad }
        // Longer while there is something to dance to
        PauseAnimation { duration: window.dancing ? 4200 : 400 }
        NumberAnimation { target: window; property: "lids"; to: 0; duration: 80 }
        NumberAnimation { target: window; property: "lids"; to: window.sleepy ? 0.45 : 1; duration: 110 }
        NumberAnimation { target: window; property: "rise"; to: 0; duration: 260; easing.type: Easing.InBack }
        PropertyAction { target: window; property: "startled"; value: false }
    }

    // Two beats a second, as good a guess as any
    SequentialAnimation on hop {
        running: window.visible && window.dancing
        loops: Animation.Infinite
        NumberAnimation { to: 5; duration: 160; easing.type: Easing.OutQuad }
        NumberAnimation { to: 0; duration: 160; easing.type: Easing.InQuad }
        PauseAnimation { duration: 180 }
    }

    SequentialAnimation {
        id: poked
        ParallelAnimation {
            NumberAnimation { target: window; property: "hop"; to: 13; duration: 130; easing.type: Easing.OutQuad }
            NumberAnimation { target: window; property: "lids"; to: 0.15; duration: 90 }
        }
        NumberAnimation { target: window; property: "hop"; to: 0; duration: 320; easing.type: Easing.OutBounce }
        NumberAnimation { target: window; property: "lids"; to: 1; duration: 120 }
    }

    visible: rise > 0 || life.running
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "quickshell"
    WlrLayershell.layer: WlrLayer.Top
    implicitWidth: 96
    implicitHeight: 64
    anchors.bottom: true
    anchors.left: true
    margins.left: spot - width / 2
    // Only Pip itself takes clicks.
    mask: Region { item: body }

    Bump {
        id: bump
        anchors.fill: parent
        screen: window.screen
        position: window.spot
        base: Theme.border
        center: width / 2
        length: 42
        depth: Math.max(0, window.rise * 26 + window.hop)
    }

    Item {
        id: body
        x: bump.center - bump.length / 2
        y: parent.height - Theme.border - bump.depth
        width: bump.length
        height: bump.depth + Theme.border

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 7
            spacing: 7
            opacity: Math.min(1, window.rise * 1.4)

            Repeater {
                model: 2

                Rectangle {
                    readonly property real open: 11 * (window.startled ? 1.25 : 1)

                    width: 9 * (window.startled ? 1.2 : 1)
                    height: Math.max(2, open * window.lids)
                    // Lids close towards the middle.
                    y: (open - height) / 2
                    radius: width / 2
                    color: Theme.text
                    clip: true

                    Rectangle {
                        width: window.startled ? 4 : 5
                        height: width
                        radius: width / 2
                        color: Theme.accentText
                        x: (parent.width - width) / 2 + window.look * 2
                        y: (parent.height - height) / 2 + 0.5
                    }
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                poked.restart();
                if (Life.sparkles)
                    Life.burst(window.screen.name, window.spot, window.screen.height - 30, Theme.pink, 9);
            }
        }
    }
}
