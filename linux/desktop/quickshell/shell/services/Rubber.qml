pragma Singleton

import Quickshell

// Curves for the edges of everything that grows out of the frame.
Singleton {
    // How far the free edge bulges and the sides are pulled in, for a box of this
    // length and depth, in pixels. The bigger it is, the stiffer.
    function bulge(wobble: real, length: real, depth: real): real {
        return wobble * 9 * Math.min(1, length / 200) * Math.pow(300 / Math.max(300, length), 0.45) * Math.min(1, depth / 60);
    }
    function pinch(wobble: real, length: real, depth: real): real {
        return wobble * Math.min(3, depth * 0.02);
    }

    // SVG path from one point to another, bent like a stiff strip by some pixels
    // in the middle. The line has to be level or upright.
    function edge(x0: real, y0: real, x1: real, y1: real, off: real): string {
        if (Math.abs(off) < 0.05)
            return `L ${x1} ${y1} `;
        return y0 === y1 ? `Q ${(x0 + x1) / 2} ${y0 + 2 * off} ${x1} ${y1} ` : `Q ${x0 + 2 * off} ${(y0 + y1) / 2} ${x1} ${y1} `;
    }
}
