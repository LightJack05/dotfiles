pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// VPN connections, through nmcli, as Quickshell doesn't know them.
Singleton {
    id: root

    // { uuid, name, active }
    property var connections: []
    readonly property bool active: connections.some(c => c.active)

    // Connection being switched, and what nmcli wants to know for it.
    property string busy: ""
    property string prompt: ""
    property string error: ""

    function toggle(connection: var): void {
        if (busy)
            return;
        busy = connection.uuid;
        prompt = error = "";
        // --ask lets nmcli request passwords and one-time codes from us.
        change.command = connection.active ? ["nmcli", "connection", "down", "uuid", connection.uuid] : ["nmcli", "--ask", "connection", "up", "uuid", connection.uuid];
        change.running = true;
    }

    function answer(secret: string): void {
        prompt = "";
        change.write(secret + "\n");
    }

    function cancel(): void {
        prompt = "";
        change.running = false;
    }

    Process {
        id: change

        property string output: ""

        stdinEnabled: true
        onStarted: output = ""

        stdout: SplitParser {
            // Prompts don't end with a newline, so take the output as it comes.
            splitMarker: ""
            onRead: data => {
                change.output += data;
                const last = change.output.split("\n").pop();
                if (/:\s*$/.test(last))
                    root.prompt = last.trim().replace(/(\s*\([^)]*\))?:$/, "");
            }
        }
        stderr: StdioCollector {
            id: errors
        }
        onExited: code => {
            // Cancelling ends nmcli with a signal; that is no error.
            if (code !== 0 && code < 128 && code !== 15)
                root.error = errors.text.trim().split("\n")[0].replace(/^Error: /, "") || "Connection failed";
            root.busy = root.prompt = "";
            list.running = true;
        }
    }

    Process {
        id: list
        running: true
        command: ["nmcli", "-t", "-f", "UUID,TYPE,ACTIVE,NAME", "connection", "show"]
        stdout: StdioCollector {
            onStreamFinished: {
                const found = [];
                for (const line of text.split("\n")) {
                    const [uuid, type, active, ...name] = line.split(":");
                    if (type === "vpn" || type === "wireguard")
                        found.push({ uuid, name: name.join(":").replace(/\\(.)/g, "$1"), active: active === "yes" });
                }
                root.connections = found;
            }
        }
    }

    Process {
        running: true
        command: ["nmcli", "monitor"]
        stdout: SplitParser {
            onRead: refresh.restart()
        }
    }

    Timer {
        id: refresh
        interval: 250
        onTriggered: list.running = true
    }
}
