import QtQuick
import QtQuick.Shapes
import Quickshell
import qs.config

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

    // The box sits in the middle of this screen's edge, unless it has a position.
    property ShellScreen screen
    property real position: -1

    readonly property Seam seam: Seam {

        readonly property real middle: root.position >= 0 ? root.position : root.screen ? (root.edge === "right" ? root.screen.height : root.screen.width) / 2 : 0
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
        return `M ${at(a - r, 0)} ` + arc(0, a, r) + `L ${at(a, d - r)} ` + arc(1, a + r, d)
            + `L ${at(b - r, d)} ` + arc(1, b, d - r) + `L ${at(b, r)} ` + arc(0, b + r, 0);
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
