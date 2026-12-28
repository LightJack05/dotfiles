pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Loudness by frequency, from low to high, 0 to 1. cava only runs while music
// plays and somebody is watching.
Singleton {
    id: root

    readonly property int count: 32
    property var levels: silence
    readonly property var silence: new Array(count).fill(0)

    // Things on screen that show the spectrum.
    property int watchers: 0

    Process {
        running: root.watchers > 0 && Players.playing
        command: ["cava", "-p", Quickshell.shellPath("data/cava.conf")]
        stdout: SplitParser {
            onRead: line => {
                const levels = line.split(";", root.count).map(v => v / 1000);
                if (levels.length === root.count)
                    root.levels = levels;
            }
        }
        onRunningChanged: {
            if (!running)
                root.levels = root.silence;
        }
    }
}
