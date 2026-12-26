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
        if (active)
            player = active;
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
