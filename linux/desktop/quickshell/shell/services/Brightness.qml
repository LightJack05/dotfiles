pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Brightness of the built-in screen, through brightnessctl.
Singleton {
    id: root

    property bool available: false
    property real value: 0

    function change(delta: real): void {
        if (!available || setter.running)
            return;
        // Keep the screen readable at the lower end.
        const target = Math.max(0.01, Math.min(1, value + delta));
        setter.command = ["brightnessctl", "-q", "-c", "backlight", "set", Math.round(target * 100) + "%"];
        setter.running = true;
    }

    Process {
        id: setter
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
