pragma Singleton

import QtQuick
import Quickshell

// Which slider to flash after a volume or brightness change.
Singleton {
    id: root

    property string kind: "volume"
    property bool shown: false

    // Open popouts that already show the value.
    property int volumeCovers: 0
    property int brightnessCovers: 0

    // Ignore the values that arrive at startup or with a new audio device.
    property bool audioSettled: false
    property bool brightnessSettled: false

    function flash(what: string): void {
        if ((what === "volume" ? volumeCovers : brightnessCovers) > 0)
            return;
        kind = what;
        shown = true;
        hide.restart();
    }

    Timer {
        id: hide
        interval: 1400
        onTriggered: root.shown = false
    }

    Timer {
        id: settle
        running: true
        interval: 700
        onTriggered: root.audioSettled = true
    }

    Connections {
        target: Audio

        function onSinkChanged(): void {
            root.audioSettled = false;
            settle.restart();
        }
        function onVolumeChanged(): void {
            if (root.audioSettled)
                root.flash("volume");
        }
        function onMutedChanged(): void {
            if (root.audioSettled)
                root.flash("volume");
        }
    }

    Connections {
        target: Brightness

        function onValueChanged(): void {
            if (root.brightnessSettled && !Brightness.automatic)
                root.flash("brightness");
            root.brightnessSettled = true;
        }
    }
}
