import QtQuick
import qs.config

// A size that bounces when growing out of an edge and leaves quickly when its
// target is 0.
//
// Not a Behavior: one that picks its curve by the same property that changes the
// value may still see the curve of the opposite direction.
QtObject {
    id: root

    property real target
    property real value
    property int openDuration: Theme.openDuration
    property real overshoot: Theme.overshoot

    property NumberAnimation animation: NumberAnimation {
        target: root
        property: "value"
        easing.overshoot: root.overshoot
    }

    Component.onCompleted: value = target
    onTargetChanged: {
        const closing = target === 0;
        animation.stop();
        animation.to = target;
        animation.duration = closing ? Theme.closeDuration : openDuration;
        animation.easing.type = closing ? Easing.OutCubic : Easing.OutBack;
        animation.start();
    }
}
