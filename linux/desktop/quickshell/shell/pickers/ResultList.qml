import QtQuick
import qs.config

// Results with a highlight that glides along.
ListView {
    id: root

    signal picked(index: int)

    readonly property PointerGate gate: PointerGate {}

    function move(step: int): void {
        if (count > 0)
            currentIndex = Math.max(0, Math.min(count - 1, currentIndex + step));
    }

    width: parent?.width ?? 0
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    highlightMoveDuration: Theme.quick
    highlightMoveVelocity: -1
    highlightResizeDuration: Theme.quick
    highlight: Rectangle {
        radius: Theme.radiusSmall
        color: Theme.accent
    }
    onModelChanged: {
        currentIndex = 0;
        positionViewAtBeginning();
    }
}
