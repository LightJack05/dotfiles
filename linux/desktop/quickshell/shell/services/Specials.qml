pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

// The special workspaces: those with a rule in the Hyprland config, whether they
// were opened yet or not, and any others that exist. Names come without the
// "special:" in front.
Singleton {
    id: root

    property var configured: []
    readonly property var names: {
        const open = Hyprland.workspaces.values.map(w => w.name).filter(n => n.startsWith("special:")).map(bare);
        return [...new Set([...configured, ...open])];
    }

    function bare(name: string): string {
        return name.replace(/^special:/, "");
    }
    // For people
    function title(name: string): string {
        const plain = bare(name);
        // The one without a name
        return plain === "special" || !plain ? "Special" : plain[0].toUpperCase() + plain.slice(1);
    }
    function icon(name: string): int {
        return ({ magic: 0xf0068, music: 0xf075a, btop: 0xf0a07, intelligence: 0xf09d1 })[name] ?? 0xf0328;
    }
    // The workspace, if it exists
    function workspace(name: string): HyprlandWorkspace {
        return Hyprland.workspaces.values.find(w => w.name === `special:${name}`) ?? null;
    }
    // Opens it on the focused monitor, or closes it there.
    function toggle(name: string): void {
        Hyprland.dispatch(`hl.dsp.workspace.toggle_special(${JSON.stringify(name === "special" ? "" : name)})`);
    }

    // From a popout that closes. While pinned it holds the focus, and when it lets
    // go, Hyprland goes back to the window below and hides the special workspace.
    function toggleSoon(name: string): void {
        later.name = name;
        later.restart();
    }
    Timer {
        id: later
        property string name: ""
        interval: 80
        onTriggered: root.toggle(name)
    }

    Component.onCompleted: rules.connected = true

    Connections {
        target: Hyprland

        function onRawEvent(event: HyprlandEvent): void {
            if (event.name === "configreloaded")
                rules.connected = true;
        }
    }

    Socket {
        id: rules

        property string answer: ""

        path: Hyprland.requestSocketPath
        onConnectedChanged: {
            if (!connected)
                return;
            answer = "";
            write("j/workspacerules");
            flush();
        }
        parser: SplitParser {
            splitMarker: ""
            onRead: data => {
                rules.answer += data;
                let list;
                try {
                    list = JSON.parse(rules.answer);
                } catch (error) {
                    // Comes in pieces; wait for the rest.
                    return;
                }
                rules.connected = false;
                root.configured = list.map(r => r.workspaceString).filter(n => n.startsWith("special:")).map(root.bare);
            }
        }
    }
}
