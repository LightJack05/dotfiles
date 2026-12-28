pragma Singleton

import Quickshell

// Where windows above the frame grow out of its border. The frame leaves its
// outline open there, or it would show as a line through the joint.
Singleton {
    id: root

    // Lists of { screen, edge, from, to } by owner.
    property var all: ({})
    property int owners: 0

    function set(owner: int, spans: var): void {
        const next = Object.assign({}, all);
        if (spans.length)
            next[owner] = spans;
        else
            delete next[owner];
        all = next;
    }

    // The spans on one edge of a screen: top, right, bottom or left.
    function on(screen: string, edge: string): var {
        return [].concat(...Object.values(all)).filter(s => s.screen === screen && s.edge === edge);
    }
}
