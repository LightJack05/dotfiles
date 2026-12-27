pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Follows the ambient light sensor. Adjusting the brightness by hand scales the
// whole curve, until automatic brightness is switched off and on again.
Singleton {
    id: root

    readonly property bool available: sensor !== "" && Brightness.available
    readonly property bool active: available && settings.enabled

    // Light in lux and the brightness for it in percent.
    readonly property var curve: [[5, 0], [10, 30], [15, 60], [60, 80], [200, 90], [350, 100]]

    property string sensor: ""
    property real scale: 1
    property real offset: 0

    // Smoothed, so that flicker doesn't count. -1 is unknown.
    property real light: -1
    property var recent: []
    // What the light asks for, and how far we have come.
    property int goal: 0
    property int position: 0

    function toggle(): void {
        settings.factor = 1;
        settings.enabled = !settings.enabled;
        light = -1;
        recent = [];
    }

    function wanted(lux: real): real {
        let [x0, y0] = curve[0];
        for (const [x, y] of curve) {
            if (lux <= x)
                return x === x0 ? y : y0 + (y - y0) * (lux - x0) / (x - x0);
            [x0, y0] = [x, y];
        }
        return y0;
    }

    function sample(raw: real): void {
        // The middle one of three readings drops short shadows and flashes.
        recent = [...recent.slice(-2), Math.max(0, (raw + offset) * scale)];
        const lux = [...recent].sort((a, b) => a - b)[Math.floor(recent.length / 2)];
        if (light < 0) {
            light = lux;
            position = Math.round(Brightness.value * 100);
            goal = position;
        } else {
            light += (lux - light) * 0.3;
        }
        const next = Math.max(1, Math.min(100, Math.round(wanted(light) * settings.factor)));
        // Ignore small changes, or the screen would never rest.
        if (Math.abs(next - goal) >= 4)
            goal = next;
    }

    Connections {
        target: Brightness

        // By the slider, the bar or the keys.
        function onAdjusted(value: real): void {
            if (!root.active || root.light < 0)
                return;
            root.position = root.goal = Math.round(value * 100);
            settings.factor = Math.max(0.2, Math.min(4, value * 100 / root.wanted(root.light)));
        }
    }

    Timer {
        running: root.active
        interval: 1000
        repeat: true
        triggeredOnStart: true
        onTriggered: reading.reload()
    }

    // Glide to the goal.
    Timer {
        running: root.active && root.position !== root.goal
        interval: 40
        repeat: true
        onTriggered: {
            const distance = root.goal - root.position;
            root.position += Math.sign(distance) * Math.max(1, Math.round(Math.abs(distance) / 15));
            Brightness.follow(root.position);
        }
    }

    FileView {
        id: reading
        path: root.sensor
        printErrors: false
        onLoaded: {
            const raw = parseFloat(text());
            if (root.active && !isNaN(raw))
                root.sample(raw);
        }
    }

    Process {
        running: true
        // The first ambient light sensor: file, scale and offset.
        command: ["sh", "-uc", 'for f in /sys/bus/iio/devices/*/in_illuminance_input /sys/bus/iio/devices/*/in_illuminance*_raw; do [ -r "$f" ] || continue; echo "$f"; case "$f" in *_raw) cat "${f%_raw}_scale" 2>/dev/null || echo 1; cat "${f%_raw}_offset" 2>/dev/null || echo 0;; *) echo 1; echo 0;; esac; break; done']
        stdout: StdioCollector {
            onStreamFinished: {
                const [file, scale, offset] = text.trim().split("\n");
                root.scale = parseFloat(scale) || 1;
                root.offset = parseFloat(offset) || 0;
                root.sensor = file ?? "";
            }
        }
    }

    FileView {
        path: Quickshell.statePath("auto-brightness.json")
        blockLoading: true
        printErrors: false
        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: settings
            property bool enabled: false
            property real factor: 1
        }
    }
}
