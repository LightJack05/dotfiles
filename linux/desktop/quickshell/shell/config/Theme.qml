pragma Singleton

import QtQuick
import Quickshell

// Every color, size and animation of the shell.
Singleton {
    // Surfaces. The frame is translucent; Hyprland blurs what is behind it.
    readonly property color frame: "#ae14151d"
    readonly property color outline: "#1effffff"
    readonly property color raised: "#14ffffff"
    readonly property color hover: "#22ffffff"

    readonly property color text: "#eceff8"
    readonly property color textDim: "#b3b9ce"
    readonly property color accentText: "#10121a"

    readonly property color accent: "#4c9dff"
    readonly property color green: "#3ecf7a"
    readonly property color teal: "#2cc9b5"
    readonly property color yellow: "#f7b53c"
    readonly property color orange: "#ff8f4a"
    readonly property color red: "#f2566b"
    readonly property color pink: "#f06fc0"
    readonly property color purple: "#a07bff"

    // Color for a load from 0 to 1, blue to red. The way through purple and pink
    // avoids a grey middle.
    readonly property var heatColors: [accent, purple, pink, orange, red]

    function heat(load: real): color {
        const place = Math.max(0, Math.min(0.9999, load)) * (heatColors.length - 1);
        const a = heatColors[Math.floor(place)];
        const b = heatColors[Math.floor(place) + 1];
        const t = place % 1;
        return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, 1);
    }

    readonly property int barHeight: 32
    readonly property int border: 4
    readonly property int radius: 12
    readonly property int radiusSmall: 8
    readonly property int padding: 14

    readonly property string font: "Adwaita Sans"
    readonly property string iconFont: "Symbols Nerd Font"
    readonly property int fontSize: 13

    // Popouts overshoot a little when opening and close without a bounce.
    readonly property int openDuration: 280
    readonly property int closeDuration: 160
    // One popout turning into another.
    readonly property int morphDuration: 340
    // Front and back edge of the workspace highlight. The back edge gives
    // way a moment later, so that one can see it stretch.
    readonly property int leadDuration: 220
    readonly property int trailDuration: 440
    readonly property var trailCurve: [0.3, 0, 0.3, 1.15, 1, 1]
    readonly property int quick: 140
    readonly property real overshoot: 1.3
}
