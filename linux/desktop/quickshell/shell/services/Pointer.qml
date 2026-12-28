pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

// Where the pointer is on the desktop, also outside of our windows. Hyprland is
// only asked while somebody watches.
Singleton {
    id: root

    property int watchers: 0
    property real x: 0
    property real y: 0

    signal moved

    Timer {
        running: root.watchers > 0
        interval: 100
        repeat: true
        onTriggered: socket.connected = true
    }
    Socket {
        id: socket
        path: Hyprland.requestSocketPath
        onConnectedChanged: {
            if (connected) {
                write("cursorpos");
                flush();
            }
        }
        parser: SplitParser {
            splitMarker: ""
            onRead: data => {
                socket.connected = false;
                const [x, y] = data.split(",").map(Number);
                if (isNaN(x) || isNaN(y))
                    return;
                root.x = x;
                root.y = y;
                root.moved();
            }
        }
    }
}
