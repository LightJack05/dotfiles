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

    // Hops, wobbles and lights
    property alias playful: settings.playful
    property alias pip: settings.pip
    // Pip speaks up by itself.
    property alias clippy: settings.clippy

    // The window of ours that Pip is visiting, or nothing
    property var host: null

    // Light running around the frame of all screens
    signal pulse(color: color)
    // Something surprised Pip.
    signal startle
    // Asks Pip to come out at a side, or anywhere, and to say something.
    signal visit(edge: string, hello: string)
    signal tip
    // Somebody knocked on an edge of a screen.
    signal knock(screen: string, edge: string, place: real)

    // Switches Pip on, and it says hello.
    function wake(): void {
        clippy = false;
        pip = true;
        hello.restart();
    }

    // Saving two settings at once makes them flicker for some milliseconds.
    Timer {
        id: hello
        interval: 60
        onTriggered: root.visit("bottom", "Hello, world!")
    }

    function light(color: color): void {
        if (playful)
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
            property bool playful: true
            property bool pip: true
            property bool clippy: false
        }
    }

    // For trying things out: qs ipc call life pulse
    IpcHandler {
        target: "life"

        function pulse(): void { root.pulse(Theme.accent); }
        function startle(): void { root.startle(); }
        // bottom, left, right, top, or empty for anywhere
        function visit(edge: string): void { root.visit(edge, ""); }
        function tip(): void { root.tip(); }
    }
}
