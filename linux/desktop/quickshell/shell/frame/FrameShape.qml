import QtQuick
import QtQuick.Shapes
import qs.config

// Border, bar and popout as one outline, so they share one translucent fill.
Shape {
    id: root

    // The popout hanging from the bar. No depth means no popout.
    property real popoutX
    property real popoutWidth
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
        const x0 = popoutX;
        const x1 = popoutX + popoutWidth;
        // Popouts that reach the border swallow the corner next to them.
        const flushLeft = depth > 0 && x0 <= left;
        const flushRight = depth > 0 && x1 >= right;
        const r = Math.min(R, depth / 2);

        const startY = flushLeft ? top + depth : top;
        const endY = flushRight ? top + depth : top;

        let path = `M ${left} ${startY + R} ` + arc(R, 1, left + R, startY);
        if (depth > 0) {
            if (!flushLeft)
                path += `L ${x0 - r} ${top} ` + arc(r, 1, x0, top + r) + `L ${x0} ${top + depth - r} ` + arc(r, 0, x0 + r, top + depth);
            if (!flushRight)
                path += `L ${x1 - r} ${top + depth} ` + arc(r, 0, x1, top + depth - r) + `L ${x1} ${top + r} ` + arc(r, 1, x1 + r, top);
        }
        path += `L ${right - R} ${endY} ` + arc(R, 1, right, endY + R);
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
