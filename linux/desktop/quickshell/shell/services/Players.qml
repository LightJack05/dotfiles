pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import qs.config

// The media player to show, its cover and the cover's main color.
Singleton {
    id: root

    property MprisPlayer player: null
    readonly property bool playing: player?.isPlaying ?? false
    // Stay around for a moment after pausing, so one can resume.
    property bool lingering: false
    // Set by the open music popout.
    property bool held: false

    // Show a card when a track starts by itself.
    property alias announce: settings.announce
    // Let the border move to the music on empty workspaces.
    property alias wave: settings.wave

    function time(seconds: real): string {
        const s = Math.max(0, Math.floor(seconds));
        return `${Math.floor(s / 60)}:${String(s % 60).padStart(2, "0")}`;
    }

    FileView {
        path: Quickshell.statePath("music.json")
        blockLoading: true
        printErrors: false
        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: settings
            property bool announce: true
            property bool wave: true
        }
    }

    // Until something plays, any player will do.
    Connections {
        target: Mpris.players

        function onValuesChanged(): void {
            if (!root.player)
                root.player = Mpris.players.values[0] ?? null;
        }
    }
    readonly property bool visible: player !== null && (playing || lingering || held)

    readonly property string artUrl: player?.trackArtUrl ?? ""
    // A local copy, as colors can only be read from local files.
    property string art: ""

    readonly property color tint: {
        let best = null;
        for (const color of quantizer.colors) {
            if (!best || color.hsvSaturation * color.hsvValue > best.hsvSaturation * best.hsvValue)
                best = color;
        }
        if (!art || !best || best.hsvSaturation < 0.12)
            return Theme.purple;
        // Bright enough to read on the dark frame.
        return Qt.hsva(best.hsvHue, Math.min(0.7, best.hsvSaturation), Math.max(0.85, best.hsvValue), 1);
    }

    readonly property MprisPlayer active: Mpris.players.values.find(p => p.isPlaying) ?? null

    onActiveChanged: {
        if (active)
            player = active;
    }
    Component.onCompleted: {
        player = active ?? Mpris.players.values[0] ?? null;
    }

    onPlayingChanged: {
        lingering = !playing;
        if (!playing)
            linger.restart();
    }

    onArtUrlChanged: {
        store.running = false;
        const inline = artUrl.startsWith("data:");
        if (!inline && !/^https?:/.test(artUrl)) {
            art = artUrl;
            return;
        }
        art = "";
        store.file = Quickshell.cachePath(`cover-${Qt.md5(artUrl)}`);
        store.input = inline ? artUrl.slice(artUrl.indexOf(",") + 1) : artUrl;
        const read = inline ? "base64 -d" : 'read -r url; curl -sfL --max-time 10 -- "$url"';
        store.command = ["sh", "-c", `mkdir -p "$(dirname "$1")"; [ -s "$1" ] || { { ${read}; } > "$1.part" && mv "$1.part" "$1"; }`, "sh", store.file];
        store.running = true;
    }

    // Saves covers from the web or from inside the metadata.
    Process {
        id: store

        property string file
        property string input

        stdinEnabled: true
        onStarted: {
            write(input + "\n");
            stdinEnabled = false;
        }
        onExited: code => {
            stdinEnabled = true;
            if (code === 0)
                root.art = "file://" + file;
        }
    }

    Timer {
        id: linger
        interval: 20000
        onTriggered: root.lingering = false
    }

    ColorQuantizer {
        id: quantizer
        source: root.art
        depth: 3
        rescaleSize: 64
    }
}
