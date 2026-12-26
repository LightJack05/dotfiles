import QtQuick
import qs.config

// One popout's content. PopoutHost has two of these to fade between.
Loader {
    id: root

    property string name: ""
    property bool shown: false
    // Wait for the other content to leave before fading in.
    property bool waits: false

    source: name ? `${name}.qml` : ""
    enabled: shown
    opacity: shown ? 1 : 0
    scale: shown ? 1 : 0.94
    visible: opacity > 0

    Behavior on opacity {
        SequentialAnimation {
            PauseAnimation { duration: root.shown && root.waits ? 70 : 0 }
            NumberAnimation { duration: root.shown ? Theme.openDuration : 90; easing.type: Easing.OutCubic }
        }
    }
    Behavior on scale {
        NumberAnimation { duration: Theme.openDuration; easing.type: Easing.OutCubic }
    }
}
