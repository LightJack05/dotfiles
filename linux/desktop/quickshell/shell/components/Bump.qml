import QtQuick
import QtQuick.Shapes
import Quickshell
import qs.config
import qs.services

// A box growing out of the bar, the bottom or the right border, for windows above
// the frame.
Shape {
    id: root

    // top, bottom or right
    property string edge: "bottom"
    // Distance between the screen edge and the inside of the border.
    property real base
    // Middle and length along the edge, and how far it reaches out.
    property real center
    property real length
    property real depth
    // Of the Reveal that moves it
    property real wobble: 0

    // The box sits in the middle of this screen's edge.
    property ShellScreen screen

    readonly property Seam seam: Seam {

        readonly property real middle: root.screen ? (root.edge === "right" ? root.screen.height : root.screen.width) / 2 : 0
        readonly property real reach: root.length / 2 + Math.min(Theme.radius, root.depth / 2)

        screen: root.screen
        spans: root.visible && root.depth > 0 ? [{ edge: root.edge, from: middle - reach, to: middle + reach }] : []
    }

    readonly property string outline: {
        const d = Math.max(0, depth);
        const r = Math.min(Theme.radius, d / 2);
        const a = center - length / 2;
        const b = center + length / 2;
        const flip = edge === "bottom" ? 0 : 1;
        // Along the edge and out of it, to x and y.
        const at = (along, out) => edge === "right" ? `${width - base - out} ${along}` : `${along} ${edge === "top" ? base + out : height - base - out}`;
        const arc = (sweep, along, out) => `A ${r} ${r} 0 0 ${sweep ^ flip} ${at(along, out)} `;
        const point = (along, out) => at(along, out).split(" ").map(Number);
        const line = (along0, out0, along1, out1, off) => Rubber.edge(...point(along0, out0), ...point(along1, out1), off);
        // Outwards on the screen
        const away = edge === "top" ? 1 : -1;
        const bulge = away * Rubber.bulge(wobble, length, d);
        const pinch = Rubber.pinch(wobble, length, d);
        return `M ${at(a - r, 0)} ` + arc(0, a, r) + line(a, r, a, d - r, pinch) + arc(1, a + r, d)
            + line(a + r, d, b - r, d, bulge) + arc(1, b, d - r) + line(b, d - r, b, r, -pinch) + arc(0, b + r, 0);
    }

    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        fillColor: Theme.frame
        strokeWidth: -1
        PathSvg { path: root.outline + "Z" }
    }
    ShapePath {
        fillColor: "transparent"
        strokeColor: Theme.outline
        strokeWidth: 1
        PathSvg { path: root.outline }
    }
}
