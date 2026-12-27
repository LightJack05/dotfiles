pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Brightness of the built-in screen, through brightnessctl.
Singleton {
    id: root

    property bool available: false
    property real value: 0
    property bool loaded: false

    readonly property int icon: value > 0.6 ? 0xf00e0 : value > 0.25 ? 0xf00df : 0xf00de

    // Somebody changed the brightness: the user here, or another program.
    signal adjusted(value: real)

    // The last change came from automatic brightness.
    property bool automatic: false
    property var followed: []

    // Percentage still to be set, or -1.
    property int pending: -1

    function set(target: real): void {
        if (!available)
            return;
        // Keep the screen readable at the lower end.
        pending = Math.max(1, Math.min(100, Math.round(target * 100)));
        followed = [];
        adjusted(pending / 100);
        apply();
    }

    // For automatic brightness.
    function follow(percent: int): void {
        pending = percent;
        // Reading back lags behind, so remember the latest few.
        followed = [...followed.slice(-5), percent];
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
                if (!root.available)
                    return;
                const value = Number(fields[2]) / Number(fields[4]);
                const known = root.loaded;
                root.loaded = true;
                if (Math.abs(value - root.value) < 0.004)
                    return;
                root.automatic = root.followed.some(p => Math.abs(p / 100 - value) < 0.006);
                root.value = value;
                if (known && !root.automatic && !setter.running && root.pending < 0)
                    root.adjusted(value);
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
