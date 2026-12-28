import QtQuick
import QtQuick.Shapes
import Quickshell
import qs.config
import qs.services

// Border, bar and popout as one outline, so they share one translucent fill.
Shape {
    id: root

    // The popout hanging from the bar. No depth means no popout. Its sides may
    // lie up to a radius past the border, which rounds the corner below it.
    property real popoutLeft
    property real popoutRight
    property real popoutDepth
    property real popoutWobble: 0

    required property ShellScreen screen

    preferredRendererType: Shape.CurveRenderer

    // Along an edge from a to b, skipping what is attached there.
    function edge(spans: var, a: real, b: real, at: var): string {
        const forward = b > a;
        const ahead = (p, q) => forward ? p > q : p < q;
        let path = "";
        let position = a;
        for (const span of [...spans].sort((s, t) => forward ? s.from - t.from : t.to - s.to)) {
            const start = forward ? span.from : span.to;
            const end = forward ? span.to : span.from;
            if (!ahead(end, position) || !ahead(b, start))
                continue;
            if (ahead(start, position))
                path += `L ${at(start)} `;
            position = ahead(end, b) ? b : end;
            path += `M ${at(position)} `;
        }
        return position === b ? path : path + `L ${at(b)} `;
    }

    // The inside of the frame, once around. Where something is attached, the
    // outline is open and the corners are square, so that only straight edges
    // meet: two rounded ones would leave a hairline.
    function trace(open: bool): string {
        const tops = Seams.on(screen.name, "top");
        const rights = Seams.on(screen.name, "right");
        const bottoms = Seams.on(screen.name, "bottom");
        const lefts = Seams.on(screen.name, "left");
        const R = Theme.radius;
        const left = Theme.border;
        const top = Theme.barHeight;
        const right = width - Theme.border;
        const bottom = height - Theme.border;
        const arc = (r, sweep, x, y) => `A ${r} ${r} 0 0 ${sweep} ${x} ${y} `;
        const covers = (spans, p) => spans.some(s => s.from <= p && p <= s.to);
        const square = (cx, cy, x, y) => open ? `M ${x} ${y} ` : `L ${cx} ${cy} L ${x} ${y} `;

        const depth = Math.max(0, popoutDepth);
        const x0 = popoutLeft;
        const x1 = popoutRight;
        const r = Math.min(R, depth / 2);
        const low = top + depth;
        const bulge = Rubber.bulge(popoutWobble, x1 - x0, depth);
        const pinch = Rubber.pinch(popoutWobble, x1 - x0, depth);
        // Where the lower edge of the popout starts
        let lowFrom = left;

        // Left side, going right along the top edge.
        let path;
        let topFrom = left + R;
        // Where the left and the right edge start below the corner.
        let startLow;
        const gapLeft = x0 - left;
        if (depth > 0 && gapLeft <= 0) {
            const corner = Math.min(R, -gapLeft);
            startLow = low + corner;
            path = `M ${left} ${startLow} ` + arc(corner, 1, left + corner, low);
            lowFrom = left + corner;
        } else {
            // A narrow gap leaves less room for its rounded corners.
            const corner = depth > 0 ? Math.min(R, gapLeft / 2) : R;
            startLow = top + corner;
            topFrom = left + corner;
            path = `M ${left} ${startLow} ` + arc(corner, 1, left + corner, top);
            if (depth > 0) {
                const c = Math.min(r, gapLeft / 2);
                path += `L ${x0 - c} ${top} ` + arc(c, 1, x0, top + c) + Rubber.edge(x0, top + c, x0, low - c, pinch) + arc(c, 0, x0 + c, low);
                lowFrom = x0 + c;
            }
        }

        // Right side, the same mirrored.
        const gapRight = right - x1;
        let rightLow;
        if (depth > 0 && gapRight <= 0) {
            const corner = Math.min(R, -gapRight);
            path += Rubber.edge(lowFrom, low, right - corner, low, bulge) + arc(corner, 1, right, low + corner);
            rightLow = low + corner;
        } else {
            if (depth > 0) {
                const c = Math.min(r, gapRight / 2);
                path += Rubber.edge(lowFrom, low, x1 - c, low, bulge) + arc(c, 0, x1, low - c) + Rubber.edge(x1, low - c, x1, top + c, -pinch) + arc(c, 1, x1 + c, top);
                topFrom = x1 + c;
            }
            const corner = depth > 0 ? Math.min(R, gapRight / 2) : R;
            path += edge(open ? tops : [], topFrom, right - corner, x => `${x} ${top}`);
            path += covers(tops, right) ? square(right, top, right, top + corner) : arc(corner, 1, right, top + corner);
            rightLow = top + corner;
        }

        path += edge(open ? rights : [], rightLow, bottom - R, y => `${right} ${y}`);
        path += covers(rights, bottom) ? square(right, bottom, right - R, bottom) : arc(R, 1, right - R, bottom);
        path += edge(open ? bottoms : [], right - R, left + R, x => `${x} ${bottom}`) + arc(R, 1, left, bottom - R);
        return path + edge(open ? lefts : [], bottom - R, startLow, y => `${left} ${y}`);
    }

    readonly property string hole: trace(false) + "Z"
    readonly property string outline: trace(true)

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
            path: root.outline
        }
    }
}
