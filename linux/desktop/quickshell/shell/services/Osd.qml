pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland

// What to flash at the bottom: the volume, the brightness, the track or flight mode.
Singleton {
    id: root

    property string kind: "volume"
    property bool shown: false

    // Open popouts that already show the value.
    property int volumeCovers: 0
    property int brightnessCovers: 0
    property int trackCovers: 0

    // Icon for what just happened to the track.
    property int action: 0

    // Ignore the values that arrive at startup or with a new audio device.
    property bool audioSettled: false
    property bool brightnessSettled: false

    function flash(what: string): void {
        if ({ volume: volumeCovers, brightness: brightnessCovers, track: trackCovers }[what] > 0)
            return;
        kind = what;
        shown = true;
        hide.restart();
    }

    Timer {
        id: hide
        interval: root.kind === "track" ? 2600 : 1400
        onTriggered: root.shown = false
    }

    // The media keys tell which way we skip; players only report a new track.
    property string intent: ""

    function expect(what: string): void {
        intent = what;
        intentTimer.restart();
    }

    Timer {
        id: intentTimer
        interval: 2500
        onTriggered: root.intent = ""
    }

    GlobalShortcut { name: "media-next"; description: "Announce the next track"; onPressed: root.expect("next") }
    GlobalShortcut { name: "media-previous"; description: "Announce the previous track"; onPressed: root.expect("previous") }

    // Seconds that were left of the track, to tell an ended from a skipped one.
    // The latest two readings, as one may fall in between two tracks.
    property var remaining: []
    property string track: ""
    property bool wasPlaying: false

    Timer {
        running: Players.playing
        interval: 1000
        repeat: true
        onTriggered: {
            const player = Players.player;
            const left = player?.lengthSupported && player.length > 0 ? player.length - player.position : Infinity;
            root.remaining = [...root.remaining.slice(-1), left];
        }
    }

    Connections {
        target: Players.player

        function onTrackTitleChanged(): void { news.restart(); }
        function onTrackArtistChanged(): void { news.restart(); }
        function onIsPlayingChanged(): void { news.restart(); }
    }
    Connections {
        target: Players

        function onPlayerChanged(): void { news.restart(); }
    }

    // Title, artist and state arrive one after the other, and skipping pauses for
    // a moment. Look at the result once that has settled.
    Timer {
        id: news
        interval: 260
        onTriggered: {
            const player = Players.player;
            const track = player ? `${player.trackTitle}\n${player.trackArtist}` : "";
            const changed = track !== root.track && root.track !== "" && player?.trackTitle;
            const toggled = Players.playing !== root.wasPlaying;
            const ended = root.remaining.some(left => left < 3);
            if (changed) {
                if (root.intent || !ended || Players.announce) {
                    root.action = root.intent === "previous" ? 0xf04ae : root.intent || !ended ? 0xf04ad : 0xf075a;
                    root.flash("track");
                }
                root.intent = "";
                root.remaining = [];
            } else if (toggled && player?.trackTitle) {
                root.action = Players.playing ? 0xf040a : 0xf03e4;
                root.flash("track");
            }
            root.track = track;
            root.wasPlaying = Players.playing;
        }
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
        target: Flight

        function onToggled(): void { root.flash("flight"); }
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
