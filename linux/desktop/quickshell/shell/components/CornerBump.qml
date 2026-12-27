import QtQuick
import QtQuick.Shapes
import Quickshell
import qs.config

// A box growing out of the top right corner, or out of the whole right side
// when it is as high as the screen. For windows above the frame.
Shape {
    id: root

    // Inside of the bar, the right border and the bottom border.
    property real topEdge
    property real base
    property real boxWidth
    property real boxHeight
    // Reaches down to the bottom border.
    property bool full: false

    property ShellScreen screen

    readonly property Seam seam: Seam {
        readonly property real right: root.screen?.width ?? 0
        readonly property real bottom: root.screen?.height ?? 0

        screen: root.screen
        spans: {
            if (root.boxWidth <= 0 || !root.full && root.boxHeight <= 0)
                return [];
            const reach = root.base + root.boxWidth + Math.min(Theme.radius, root.boxWidth / 2);
            const spans = [
                { edge: "top", from: right - reach, to: right },
                { edge: "right", from: 0, to: root.full ? bottom : root.topEdge + root.boxHeight + Theme.radius }
            ];
            return root.full ? [...spans, { edge: "bottom", from: right - reach, to: right }] : spans;
        }
    }

    readonly property string outline: {
        const right = width - base;
        const w = Math.max(0, boxWidth);
        const low = full ? height - base : topEdge + Math.max(0, boxHeight);
        const r = Math.max(0, Math.min(Theme.radius, w / 2, (low - topEdge) / 2));
        const x = right - w;
        const arc = (sweep, px, py) => `A ${r} ${r} 0 0 ${sweep} ${px} ${py} `;
        let path = `M ${x - r} ${topEdge} ` + arc(1, x, topEdge + r);
        if (full)
            path += `L ${x} ${low - r} ` + arc(1, x - r, low);
        else
            path += `L ${x} ${low - r} ` + arc(0, x + r, low) + `L ${right - r} ${low} ` + arc(1, right, low + r);
        return path;
    }

    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        fillColor: Theme.frame
        strokeWidth: -1
        PathSvg { path: `${root.outline} ${root.full ? `L ${root.width - root.base} ${root.height - root.base}` : ""} L ${root.width - root.base} ${root.topEdge} Z` }
    }
    ShapePath {
        fillColor: "transparent"
        strokeColor: Theme.outline
        strokeWidth: 1
        PathSvg { path: root.outline }
    }
}
