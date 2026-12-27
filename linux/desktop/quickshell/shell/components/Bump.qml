import QtQuick
import QtQuick.Shapes
import qs.config

// A box growing out of the bottom or right border, for windows above the frame.
Shape {
    id: root

    property string edge: "bottom"
    // Distance between the screen edge and the inside of the border.
    property real base
    // Middle and length along the edge, and how far it reaches out.
    property real center
    property real length
    property real depth

    readonly property string outline: {
        const d = Math.max(0, depth);
        const r = Math.min(Theme.radius, d / 2);
        const a = center - length / 2;
        const b = center + length / 2;
        const flip = edge === "bottom" ? 0 : 1;
        // Along the edge and out of it, to x and y.
        const at = (along, out) => edge === "bottom" ? `${along} ${height - base - out}` : `${width - base - out} ${along}`;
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
