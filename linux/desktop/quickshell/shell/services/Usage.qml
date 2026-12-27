pragma Singleton

import Quickshell
import Quickshell.Io

// How often apps and emojis were picked, to list favorites first.
Singleton {
    id: root

    property alias apps: counts.apps
    property alias emojis: counts.emojis

    function count(kind: string, id: string): void {
        const next = Object.assign({}, counts[kind]);
        next[id] = (next[id] ?? 0) + 1;
        counts[kind] = next;
        file.writeAdapter();
    }

    FileView {
        id: file
        path: Quickshell.statePath("usage.json")
        blockLoading: true
        // Missing until something was picked.
        printErrors: false

        JsonAdapter {
            id: counts
            property var apps: ({})
            property var emojis: ({})
        }
    }
}
