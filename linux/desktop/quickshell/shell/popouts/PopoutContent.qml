import QtQuick
import qs.config
import qs.frame

// One popout's content. PopoutHost has two of these to fade between.
Loader {
    id: root

    property string name: ""
    property string key: ""
    property var payload: null
    property PopoutState popouts
    property bool shown: false
    // Wait for the other content to leave before fading in.
    property bool waits: false

    source: name ? `${name}.qml` : ""
    onLoaded: {
        // Handed to the popouts that ask for them.
        if ("payload" in item)
            item.payload = payload;
        if ("popouts" in item)
            item.popouts = popouts;
    }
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
