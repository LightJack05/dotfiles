pragma Singleton

import Quickshell

// Curves for the edges of everything that grows out of the frame.
Singleton {
    // How far the free edge bulges and the sides are pulled in, for a box of this
    // length and depth. Bigger things give more, but nothing gives much.
    function bulge(wobble: real, length: real, depth: real): real {
        return wobble * Math.min(24, length * 0.07) * Math.min(1, depth / 60);
    }
    function pinch(wobble: real, length: real, depth: real): real {
        return wobble * Math.min(12, length * 0.035, depth * 0.06);
    }

    // SVG path from one point to another that leaves and arrives straight but is
    // off by some pixels in the middle. The line has to be level or upright.
    function edge(x0: real, y0: real, x1: real, y1: real, off: real): string {
        if (Math.abs(off) < 0.05)
            return `L ${x1} ${y1} `;
        const level = y0 === y1;
        const at = (t, o) => level ? `${x0 + (x1 - x0) * t} ${y0 + o}` : `${x0 + o} ${y0 + (y1 - y0) * t}`;
        return `C ${at(0.25, 0)} ${at(0.25, off)} ${at(0.5, off)} C ${at(0.75, off)} ${at(0.75, 0)} ${x1} ${y1} `;
    }
}
