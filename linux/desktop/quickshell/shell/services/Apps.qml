pragma Singleton

import Quickshell
import Quickshell.Hyprland

// Starts programs through Hyprland, so restarting the shell doesn't kill them.
Singleton {
    // Quote one shell argument.
    function quote(text: string): string {
        return "'" + text.replace(/'/g, "'\\''") + "'";
    }

    // Runs a shell command line.
    function run(command: string): void {
        const lua = command.replace(/\\/g, "\\\\").replace(/"/g, '\\"').replace(/\n/g, "\\n").replace(/\r/g, "\\r");
        // Lua dispatcher syntax, as our Hyprland config is written in Lua.
        Hyprland.dispatch(`hl.dsp.exec_cmd("${lua}")`);
    }

    function launch(entry: DesktopEntry): void {
        let command = entry.command.map(quote).join(" ");
        if (entry.runInTerminal)
            command = "kitty " + command;
        if (entry.workingDirectory)
            command = `cd ${quote(entry.workingDirectory)} && ${command}`;
        run(command);
    }

    function copy(text: string): void {
        run(`printf %s ${quote(text)} | wl-copy`);
    }

    // Types into the focused window and copies as well.
    function type(text: string): void {
        // Wait until the picker is gone and the window has the keyboard back.
        run(`sleep 0.3; wtype ${quote(text)}; printf %s ${quote(text)} | wl-copy`);
    }
}
