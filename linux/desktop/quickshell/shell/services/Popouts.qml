pragma Singleton

import Quickshell
import Quickshell.Io

// Lets keybinds open popouts: qs ipc call popout toggle <name>
Singleton {
    id: root

    signal toggleRequested(name: string)

    IpcHandler {
        target: "popout"

        function toggle(name: string): void {
            root.toggleRequested(name);
        }
    }
}
