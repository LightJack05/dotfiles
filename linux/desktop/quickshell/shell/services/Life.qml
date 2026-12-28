pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import qs.config

// Little moments that make the desktop feel alive. All of them are short and
// caused by something; nothing runs all the time.
Singleton {
    id: root

    property alias sparkles: settings.sparkles
    property alias pip: settings.pip

    // Sparks at a point of a screen
    signal burst(screen: string, x: real, y: real, color: color, count: int)
    // Light running around the frame of all screens
    signal pulse(color: color)
    // Something surprised Pip.
    signal startle

    // Sparks from the middle of an item. Works in windows that fill the screen.
    function spark(item: Item, color: color, count: int): void {
        const window = item.QsWindow.window;
        if (!sparkles || !window?.screen)
            return;
        const place = item.mapToItem(null, item.width / 2, item.height / 2);
        burst(window.screen.name, place.x, place.y, color, count);
    }

    function light(color: color): void {
        if (sparkles)
            pulse(color);
    }

    Connections {
        target: UPower

        function onOnBatteryChanged(): void {
            if (greeted.running)
                return;
            root.light(UPower.onBattery ? Theme.orange : Theme.green);
        }
    }

    // Hello, once everything is on screen. Readings settle before that.
    Timer {
        id: greeted
        running: true
        interval: 1200
        onTriggered: root.light(Theme.accent)
    }

    FileView {
        path: Quickshell.statePath("life.json")
        blockLoading: true
        printErrors: false
        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: settings
            property bool sparkles: true
            property bool pip: true
        }
    }

    // For trying things out: qs ipc call life pulse
    IpcHandler {
        target: "life"

        function pulse(): void { root.pulse(Theme.accent); }
        function startle(): void { root.startle(); }
    }
}
