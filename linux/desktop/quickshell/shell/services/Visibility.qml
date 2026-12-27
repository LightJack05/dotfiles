pragma Singleton

import Quickshell
import Quickshell.Io

// Hides bar and border: qs -c desktop ipc call shell toggle
Singleton {
    id: root

    property bool shown: true

    IpcHandler {
        target: "shell"

        function toggle(): void {
            root.shown = !root.shown;
        }
    }
}
