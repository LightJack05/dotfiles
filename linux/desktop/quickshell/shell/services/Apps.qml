pragma Singleton

import Quickshell
import Quickshell.Hyprland

// Starts programs through Hyprland, so restarting the shell doesn't kill them.
Singleton {
    function run(command: string): void {
        // Lua dispatcher syntax, as our Hyprland config is written in Lua.
        Hyprland.dispatch(`hl.dsp.exec_cmd(${JSON.stringify(command)})`);
    }
}
