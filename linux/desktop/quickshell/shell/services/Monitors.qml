pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland

Singleton {
    id: root

    // Name of the focused monitor.
    property string focused: Hyprland.focusedMonitor?.name ?? ""

    // Open special workspaces by monitor, as far as they changed since the start.
    property var specials: ({})

    // Name of the special workspace open on a screen, or nothing.
    function special(screen: ShellScreen): string {
        return specials[screen.name] ?? Hyprland.monitorFor(screen)?.lastIpcObject.specialWorkspace?.name ?? "";
    }

    // Windows on the visible workspace and on a special one above it.
    function windows(screen: ShellScreen): var {
        const name = special(screen);
        const above = name ? Hyprland.workspaces.values.find(w => w.name === name)?.toplevels.values ?? [] : [];
        return [...(Hyprland.monitorFor(screen)?.activeWorkspace?.toplevels.values ?? []), ...above];
    }

    // Whether only the wallpaper is visible.
    function empty(screen: ShellScreen): bool {
        return (Hyprland.monitorFor(screen)?.activeWorkspace ?? null) !== null && special(screen) === "" && windows(screen).length === 0;
    }

    // Whether a fullscreen window hides the bar. Hyprland's own flag is also set
    // for maximized windows, which leave the bar visible.
    function covered(screen: ShellScreen): bool {
        return windows(screen).some(w => w.wayland?.fullscreen ?? false);
    }

    Timer {
        id: refresh
        interval: 50
        onTriggered: Hyprland.refreshToplevels()
    }

    // Quickshell 0.3.2 looks up the workspace in these events by name, but gets
    // an id. With renamed workspaces it then forgets the active one, and counts
    // new windows for a workspace that doesn't exist. So ask again.
    Connections {
        target: Hyprland

        function onRawEvent(event: HyprlandEvent): void {
            if (event.name === "focusedmonv2") {
                root.focused = event.parse(2)[0];
                Hyprland.refreshMonitors();
            } else if (["openwindow", "movewindowv2"].includes(event.name)) {
                // Not restarted, or many windows at login would put it off.
                refresh.start();
            } else if (event.name === "activespecialv2") {
                const [, name, monitor] = event.parse(3);
                root.specials = Object.assign({}, root.specials, { [monitor]: name });
            }
        }
    }
}
