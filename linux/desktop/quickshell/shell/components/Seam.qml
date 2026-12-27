import QtQuick
import Quickshell
import qs.services

// Opens the outline of the frame while something is attached to it.
QtObject {
    id: root

    property ShellScreen screen
    // List of { edge, from, to } in the coordinates of the screen.
    property var spans: []

    property int owner: -1

    function update(): void {
        if (owner >= 0)
            Seams.set(owner, screen ? spans.map(span => Object.assign({ screen: screen.name }, span)) : []);
    }

    onSpansChanged: update()
    onScreenChanged: update()
    Component.onCompleted: {
        owner = Seams.owners++;
        update();
    }
    Component.onDestruction: Seams.set(owner, [])
}
