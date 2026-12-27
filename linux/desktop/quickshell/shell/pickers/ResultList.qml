import QtQuick
import Quickshell
import qs.config

// Results with a highlight that glides along.
ListView {
    id: root

    property var results: []
    // Property that identifies a result. Rows that stay in the results are kept
    // instead of rebuilt, which would make them flicker with every letter.
    property string key

    signal picked(index: int)

    readonly property PointerGate gate: PointerGate {}

    function move(step: int): void {
        if (count > 0)
            select(Math.max(0, Math.min(count - 1, currentIndex + step)));
    }

    function select(index: int): void {
        gliding = true;
        currentIndex = index;
    }

    function reset(): void {
        gliding = false;
        currentIndex = 0;
        positionViewAtBeginning();
    }

    // The highlight glides when moved, but jumps to the top for new results.
    property bool gliding: false

    width: parent?.width ?? 0
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    highlightMoveDuration: gliding ? Theme.quick : 0
    highlightMoveVelocity: -1
    highlightResizeDuration: gliding ? Theme.quick : 0
    highlight: Rectangle {
        radius: Theme.radiusSmall
        color: Theme.accent
    }
    model: ScriptModel {
        values: root.results
        objectProp: root.key
    }
    // Once the rows are updated.
    onResultsChanged: Qt.callLater(reset)
}
