pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Brightness of the built-in screen, through brightnessctl.
Singleton {
    id: root

    property bool available: false
    property real value: 0

    readonly property int icon: value > 0.6 ? 0xf00e0 : value > 0.25 ? 0xf00df : 0xf00de

    // Percentage still to be set, or -1.
    property int pending: -1

    function set(target: real): void {
        if (!available)
            return;
        // Keep the screen readable at the lower end.
        pending = Math.max(1, Math.min(100, Math.round(target * 100)));
        apply();
    }

    function change(delta: real): void {
        set((pending >= 0 ? pending / 100 : value) + delta);
    }

    function apply(): void {
        if (pending < 0 || setter.running)
            return;
        setter.command = ["brightnessctl", "-q", "-c", "backlight", "set", pending + "%"];
        pending = -1;
        setter.running = true;
    }

    Process {
        id: setter
        // Dragging asks faster than brightnessctl runs; only the latest counts.
        onExited: root.apply()
    }

    Process {
        id: reader

        running: true
        command: ["brightnessctl", "-m", "-c", "backlight"]
        stdout: StdioCollector {
            // device,class,current,percent,max
            onStreamFinished: {
                const fields = text.split("\n")[0].split(",");
                root.available = fields.length >= 5 && Number(fields[4]) > 0;
                if (root.available)
                    root.value = Number(fields[2]) / Number(fields[4]);
            }
        }
    }

    // The kernel announces every change, whoever makes it.
    Process {
        running: true
        command: ["udevadm", "monitor", "--udev", "--subsystem-match=backlight"]
        stdout: SplitParser {
            onRead: line => {
                if (line.includes("change"))
                    reader.running = true;
            }
        }
    }
}
