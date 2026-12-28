import QtQuick
import Quickshell
import qs.services

// Enough bursts for a few things happening at once.
Scope {
    id: root

    Burst { id: first }
    Burst { id: second }
    Burst { id: third }

    Connections {
        target: Life

        function onBurst(screen: string, x: real, y: real, color: color, count: int): void {
            const where = Quickshell.screens.find(s => s.name === screen);
            const burst = [first, second, third].find(b => !b.busy);
            if (where && burst)
                burst.fire(where, x, y, color, count);
        }
    }
}
