import QtQuick

// A little hop, as a transform: transform: Hop { id: hop } and hop.play().
Translate {
    id: root

    property real height: 3

    property SequentialAnimation motion: SequentialAnimation {
        PauseAnimation { id: pause; duration: 0 }
        NumberAnimation { target: root; property: "y"; to: -root.height; duration: 90 + 5 * root.height; easing.type: Easing.OutQuad }
        NumberAnimation { target: root; property: "y"; to: 0; duration: 260 + 10 * root.height; easing.type: Easing.OutBounce }
    }

    function play(delay = 0): void {
        motion.stop();
        pause.duration = delay;
        motion.start();
    }
}
