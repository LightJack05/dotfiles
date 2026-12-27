pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Shows the pictures below ~/Wallpapers in random order, one after the other.
// hyprpaper only picks the first one: it stops rotating once it was told what to
// show.
Singleton {
    id: root

    readonly property bool available: files.length > 0
    // Name of the current picture, for people.
    property string title: ""

    property var files: []
    // Shuffled files still to be shown.
    property var queue: []

    function next(): void {
        if (!available)
            return;
        if (queue.length === 0)
            queue = shuffled(files);
        const [file, ...rest] = queue;
        queue = rest;
        title = file.split("/").pop().replace(/\.[^.]+$/, "").replace(/[-_]+/g, " ");
        // For all monitors
        Quickshell.execDetached(["hyprctl", "hyprpaper", "wallpaper", `,${file}`]);
        rotation.restart();
    }

    function shuffled(list: var): var {
        const result = [...list];
        for (let i = result.length - 1; i > 0; i--) {
            const j = Math.floor(Math.random() * (i + 1));
            [result[i], result[j]] = [result[j], result[i]];
        }
        return result;
    }

    Timer {
        id: rotation
        running: root.available
        interval: 5 * 60 * 1000
        repeat: true
        onTriggered: root.next()
    }

    Process {
        running: true
        // hyprctl separates its arguments by commas, so names can't have any.
        command: ["sh", "-uc", 'find -L "$HOME/Wallpapers" -type f \\( -iname "*.png" -o -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.webp" \\) ! -path "*,*" ! -path "*/.*" 2>/dev/null']
        stdout: StdioCollector {
            onStreamFinished: root.files = text.split("\n").filter(f => f)
        }
    }

    IpcHandler {
        target: "wallpaper"

        function next(): void {
            root.next();
        }
    }
}
