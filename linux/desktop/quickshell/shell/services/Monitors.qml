pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland

Singleton {
    id: root

    // Name of the focused monitor.
    property string focused: Hyprland.focusedMonitor?.name ?? ""

    // Whether a fullscreen window hides the bar. Hyprland's own flag is also set
    // for maximized windows, which leave the bar visible.
    function covered(screen: ShellScreen): bool {
        const windows = Hyprland.monitorFor(screen)?.activeWorkspace?.toplevels.values ?? [];
        return windows.some(w => w.wayland?.fullscreen ?? false);
    }

    // Quickshell 0.3.2 looks up the workspace in this event by name, but gets an
    // id. With renamed workspaces it then forgets the active one, so ask again.
    Connections {
        target: Hyprland

        function onRawEvent(event: HyprlandEvent): void {
            if (event.name === "focusedmonv2") {
                root.focused = event.parse(2)[0];
                Hyprland.refreshMonitors();
            }
        }
    }
}
