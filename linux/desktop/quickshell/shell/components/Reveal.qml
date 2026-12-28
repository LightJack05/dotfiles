import QtQuick
import qs.config
import qs.services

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

    // For the shapes: 1 is stretched out, then it swings around 0 until it rests.
    property real wobble: 0
    // How much it takes part in that
    property real rubber: 1
    // How long it swings. Big things are stiffer.
    property int settle: 480

    // Back past the middle once, and done.
    property real strain: 0
    property real phase: 1
    onPhaseChanged: {
        if (swing.running)
            wobble = strain * Math.cos(3 * Math.PI * phase) * Math.exp(-3 * phase) * (1 - phase);
    }

    function shake(strength: real): void {
        if (!Life.playful || rubber === 0)
            return;
        swing.stop();
        strain = strength * rubber;
        pull.to = strain;
        swing.start();
    }

    property SequentialAnimation swing: SequentialAnimation {
        NumberAnimation { id: pull; target: root; property: "wobble"; duration: 100; easing.type: Easing.OutQuad }
        NumberAnimation { target: root; property: "phase"; from: 0; to: 1; duration: root.settle }
    }
    property NumberAnimation relax: NumberAnimation { target: root; property: "wobble"; to: 0; duration: Theme.closeDuration }

    property NumberAnimation animation: NumberAnimation {
        target: root
        property: "value"
        easing.overshoot: root.overshoot
    }

    Component.onCompleted: value = target
    onTargetChanged: {
        const closing = target === 0;
        if (closing) {
            swing.stop();
            relax.restart();
        } else {
            relax.stop();
            // Opening pulls more than getting a bit bigger or smaller.
            shake(value < target * 0.3 ? 1 : target > value ? 0.5 : -0.4);
        }
        animation.stop();
        animation.to = target;
        animation.duration = closing ? Theme.closeDuration : openDuration;
        animation.easing.type = closing ? Easing.OutCubic : Easing.OutBack;
        animation.start();
    }
}
