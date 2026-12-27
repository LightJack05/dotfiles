pragma Singleton

import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

// Which picker is open, by file name in pickers/, or none.
Singleton {
    id: root

    property string open: ""

    function toggle(name: string): void {
        open = open === name ? "" : name;
    }

    // Bound in Hyprland as quickshell:<name>.
    GlobalShortcut { name: "apps"; description: "Launcher"; onPressed: root.toggle("Launcher") }
    GlobalShortcut { name: "clipboard"; description: "Clipboard history"; onPressed: root.toggle("Clips") }
    GlobalShortcut { name: "emoji"; description: "Emoji picker"; onPressed: root.toggle("EmojiGrid") }

    IpcHandler {
        target: "picker"

        function toggle(name: string): void {
            root.toggle(name);
        }
    }
}
