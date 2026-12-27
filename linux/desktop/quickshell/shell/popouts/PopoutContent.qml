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
    opacity: 0
    scale: shown ? 1 : 0.94
    visible: opacity > 0

    onShownChanged: {
        fade.stop();
        pause.duration = shown && waits ? 70 : 0;
        change.duration = shown ? Theme.openDuration : 90;
        change.to = shown ? 1 : 0;
        fade.start();
    }

    SequentialAnimation {
        id: fade

        PauseAnimation { id: pause }
        NumberAnimation { id: change; target: root; property: "opacity"; easing.type: Easing.OutCubic }
    }

    Behavior on scale {
        NumberAnimation { duration: Theme.openDuration; easing.type: Easing.OutCubic }
    }
}
