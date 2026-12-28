import QtQuick

// Nudges a workspace along when the highlight comes its way: one after the other
// and each a bit less.
Translate {
    id: root

    // Rank 0 is the active one, which only leans over inside the highlight.
    function push(rank: int, direction: int): void {
        motion.stop();
        wait.duration = 70 * rank;
        out.to = direction * (rank === 0 ? 4 : 10 * Math.pow(0.65, rank - 1));
        motion.start();
    }

    property SequentialAnimation motion: SequentialAnimation {
        PauseAnimation { id: wait }
        NumberAnimation { id: out; target: root; property: "x"; duration: 180; easing.type: Easing.OutCubic }
        NumberAnimation { target: root; property: "x"; to: 0; duration: 520; easing.type: Easing.InOutBack; easing.overshoot: 1.2 }
    }
}
