pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Networking

// Flight mode: switches every radio off, and back on what was on before. As on a
// phone, Bluetooth or Wi-Fi can be switched on again without leaving it.
Singleton {
    id: root

    readonly property bool active: settings.active
    // Radios by kind: true is on. Only the kinds this machine has.
    property var radios: ({})
    readonly property bool available: Object.keys(radios).length > 0

    // By key or button, for the display at the bottom
    signal toggled

    function toggle(): void {
        // A bouncing key
        if (!available || pause.running)
            return;
        pause.restart();
        if (active) {
            const before = settings.before;
            settings.active = false;
            for (const kind of before)
                radio.send(`unblock ${kind}`);
            back.restart();
        } else {
            settings.before = Object.keys(radios).filter(kind => radios[kind]);
            settings.powered = Bluetooth.defaultAdapter?.enabled ?? false;
            settings.active = true;
            back.stop();
            wantsBluetooth = false;
            radio.send("block all");
        }
        toggled();
    }

    property bool wantsBluetooth: false

    // BlueZ can't switch on an adapter that is blocked.
    function setBluetooth(on: bool): void {
        const adapter = Bluetooth.defaultAdapter;
        if (on && radios.bluetooth === false) {
            wantsBluetooth = true;
            radio.send("unblock bluetooth");
        } else if (adapter) {
            wantsBluetooth = false;
            adapter.enabled = on;
        }
    }

    onRadiosChanged: {
        if (wantsBluetooth && radios.bluetooth)
            power.restart();
    }

    Timer { id: pause; interval: 400 }

    // NetworkManager and BlueZ switch on again by themselves. If not, help them.
    Timer {
        id: back
        interval: 2000
        onTriggered: {
            if (settings.before.includes("wlan") && !Networking.wifiEnabled)
                Networking.wifiEnabled = true;
            if (settings.powered && Bluetooth.defaultAdapter && !Bluetooth.defaultAdapter.enabled)
                Bluetooth.defaultAdapter.enabled = true;
        }
    }

    // It takes BlueZ a moment to notice.
    Timer {
        id: power
        interval: 400
        onTriggered: {
            root.wantsBluetooth = false;
            if (Bluetooth.defaultAdapter && !Bluetooth.defaultAdapter.enabled)
                Bluetooth.defaultAdapter.enabled = true;
        }
    }

    Process {
        id: radio

        property bool first: true

        function send(command: string): void {
            write(command + "\n");
        }

        running: true
        command: ["wireless-switch"]
        stdinEnabled: true
        stdout: SplitParser {
            onRead: line => {
                const radios = {};
                for (const part of line.split(" ").filter(p => p)) {
                    const [kind, state] = part.split("=");
                    radios[kind] = state === "on";
                }
                root.radios = radios;
                // Somebody switched everything on while we weren't there.
                if (radio.first && root.active && root.available && Object.values(radios).every(on => on))
                    settings.active = false;
                radio.first = false;
            }
        }
        stderr: SplitParser { onRead: line => console.warn("wireless-switch:", line) }
    }

    FileView {
        path: Quickshell.statePath("flight.json")
        blockLoading: true
        printErrors: false
        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: settings
            property bool active: false
            // Kinds to switch on again
            property list<string> before: []
            // Bluetooth was in use, not only allowed
            property bool powered: false
        }
    }

    // Bound in Hyprland as quickshell:flight-mode.
    GlobalShortcut {
        name: "flight-mode"
        description: "Flight mode"
        onPressed: root.toggle()
    }
    IpcHandler {
        target: "flight"

        function toggle(): void { root.toggle(); }
    }
}
