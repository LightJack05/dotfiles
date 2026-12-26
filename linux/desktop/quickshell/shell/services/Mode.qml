pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

// The active Hyprland submap.
Singleton {
    id: root

    property string name: "NORMAL"

    function set(submap: string): void {
        root.name = submap === "" || submap === "default" || submap === "reset" ? "NORMAL" : submap;
    }

    Connections {
        target: Hyprland

        function onRawEvent(event: HyprlandEvent): void {
            if (event.name === "submap")
                root.set(event.data);
        }
    }

    Process {
        running: true
        command: ["hyprctl", "submap"]
        stdout: StdioCollector {
            onStreamFinished: root.set(text.trim())
        }
    }
}
