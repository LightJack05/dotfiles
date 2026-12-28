import QtQuick
import Quickshell
import qs.components
import qs.frame
import qs.services

// All special workspaces. A click opens one or, if it is in front, closes it.
Column {
    id: root

    property PopoutState popouts: null
    readonly property string open: Specials.bare(root.QsWindow.window?.screen ? Monitors.special(root.QsWindow.window.screen) : "")

    width: 250
    spacing: 6

    Header { text: "Special workspaces" }

    Repeater {
        model: ScriptModel {
            values: Specials.names
        }

        Entry {
            required property string modelData
            readonly property var windows: Specials.workspace(modelData)?.toplevels.values ?? []

            icon: Specials.icon(modelData)
            title: Specials.title(modelData)
            subtitle: windows.length === 0 ? "Empty" : windows.length === 1 ? windows[0].title : `${windows.length} windows`
            active: root.open === modelData
            onClicked: {
                root.popouts?.close();
                Specials.toggleSoon(modelData);
            }
        }
    }

    Entry {
        visible: Specials.names.length === 0
        enabled: false
        icon: 0xf0328
        title: "None yet"
    }
}
