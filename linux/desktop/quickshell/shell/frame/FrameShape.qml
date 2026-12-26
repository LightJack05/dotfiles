import QtQuick
import QtQuick.Shapes
import qs.config

// Border, bar and popout as one outline, so they share one translucent fill.
Shape {
    id: root

    // The popout hanging from the bar. No depth means no popout. Its sides may
    // lie up to a radius past the border, which rounds the corner below it.
    property real popoutLeft
    property real popoutRight
    property real popoutDepth

    preferredRendererType: Shape.CurveRenderer

    readonly property string hole: {
        const R = Theme.radius;
        const left = Theme.border;
        const top = Theme.barHeight;
        const right = width - Theme.border;
        const bottom = height - Theme.border;
        const arc = (r, sweep, x, y) => `A ${r} ${r} 0 0 ${sweep} ${x} ${y} `;

        const depth = Math.max(0, popoutDepth);
        const x0 = popoutLeft;
        const x1 = popoutRight;
        const r = Math.min(R, depth / 2);
        const low = top + depth;

        // Left side, going right along the top edge.
        let path;
        const gapLeft = x0 - left;
        if (depth > 0 && gapLeft <= 0) {
            const corner = Math.min(R, -gapLeft);
            path = `M ${left} ${low + corner} ` + arc(corner, 1, left + corner, low);
        } else {
            // A narrow gap leaves less room for its rounded corners.
            const corner = depth > 0 ? Math.min(R, gapLeft / 2) : R;
            path = `M ${left} ${top + corner} ` + arc(corner, 1, left + corner, top);
            if (depth > 0) {
                const c = Math.min(r, gapLeft / 2);
                path += `L ${x0 - c} ${top} ` + arc(c, 1, x0, top + c) + `L ${x0} ${low - c} ` + arc(c, 0, x0 + c, low);
            }
        }

        // Right side, the same mirrored.
        const gapRight = right - x1;
        if (depth > 0 && gapRight <= 0) {
            const corner = Math.min(R, -gapRight);
            path += `L ${right - corner} ${low} ` + arc(corner, 1, right, low + corner);
        } else {
            if (depth > 0) {
                const c = Math.min(r, gapRight / 2);
                path += `L ${x1 - c} ${low} ` + arc(c, 0, x1, low - c) + `L ${x1} ${top + c} ` + arc(c, 1, x1 + c, top);
            }
            const corner = depth > 0 ? Math.min(R, gapRight / 2) : R;
            path += `L ${right - corner} ${top} ` + arc(corner, 1, right, top + corner);
        }

        path += `L ${right} ${bottom - R} ` + arc(R, 1, right - R, bottom);
        path += `L ${left + R} ${bottom} ` + arc(R, 1, left, bottom - R) + "Z";
        return path;
    }

    ShapePath {
        fillColor: Theme.frame
        fillRule: ShapePath.OddEvenFill
        strokeWidth: -1

        PathSvg {
            path: `M 0 0 H ${root.width} V ${root.height} H 0 Z ${root.hole}`
        }
    }

    ShapePath {
        fillColor: "transparent"
        strokeColor: Theme.outline
        strokeWidth: 1

        PathSvg {
            path: root.hole
        }
    }
}
