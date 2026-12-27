pragma Singleton

import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property var all: JSON.parse(file.text()).map(([char, name, words]) => ({ char, name, words }))

    FileView {
        id: file
        path: Quickshell.shellPath("data/emojis.json")
        blockLoading: true
    }
}
