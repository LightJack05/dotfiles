pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property bool available: sink?.audio != null
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? false

    function change(delta: real): void {
        if (available)
            sink.audio.volume = Math.max(0, Math.min(1, volume + delta));
    }

    function toggleMute(): void {
        if (available)
            sink.audio.muted = !sink.audio.muted;
    }

    // Volume and mute are only live while the node is tracked.
    PwObjectTracker {
        objects: [root.sink]
    }
}
