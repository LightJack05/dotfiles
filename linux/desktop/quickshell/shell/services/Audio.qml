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
    readonly property int icon: muted ? 0xf0581 : volume > 0.6 ? 0xf057e : volume > 0.2 ? 0xf0580 : 0xf057f

    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property bool sourceAvailable: source?.audio != null
    readonly property real sourceVolume: source?.audio?.volume ?? 0
    readonly property bool sourceMuted: source?.audio?.muted ?? false

    // EasyEffects hooks its own virtual devices in; they are not for selecting.
    readonly property var devices: Pipewire.nodes.values.filter(n => n.audio && !n.isStream && !/^(easyeffects|ee)_/.test(n.name))
    readonly property var sinks: devices.filter(n => n.isSink)
    readonly property var sources: devices.filter(n => !n.isSink)

    function label(node: PwNode): string {
        return node.description || node.nickname || node.name;
    }

    function set(value: real): void {
        if (available)
            sink.audio.volume = Math.max(0, Math.min(1, value));
    }

    function change(delta: real): void {
        set(volume + delta);
    }

    function toggleMute(): void {
        if (available)
            sink.audio.muted = !sink.audio.muted;
    }

    function setSource(value: real): void {
        if (sourceAvailable)
            source.audio.volume = Math.max(0, Math.min(1, value));
    }

    function toggleSourceMute(): void {
        if (sourceAvailable)
            source.audio.muted = !source.audio.muted;
    }

    function select(node: PwNode): void {
        if (node.isSink)
            Pipewire.preferredDefaultAudioSink = node;
        else
            Pipewire.preferredDefaultAudioSource = node;
    }

    // Volume and mute are only live while the node is tracked.
    PwObjectTracker {
        objects: [root.sink, root.source].filter(n => n)
    }
}
