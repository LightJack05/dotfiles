import QtQuick
import Quickshell
import qs.config
import qs.services

// Knocking on the edge of the screen calls Pip: the pointer bumps into it twice
// at the same place, or double-clicks the border.
Item {
    id: root

    required property ShellScreen screen

    // The edge the pointer is touching
    property string touching: ""
    // The knock before
    property string edge: ""
    property real place: 0
    property real time: 0

    function follow(x: real, y: real): void {
        const depths = { top: y, left: x, right: width - x, bottom: height - y };
        if (touching) {
            // Lets go a bit further in, so that a trembling hand is no knock.
            if (depths[touching] > (touching === "top" ? 12 : 3))
                touching = "";
            return;
        }
        const side = Object.keys(depths).reduce((a, b) => depths[b] < depths[a] ? b : a);
        if (depths[side] > 1.5)
            return;
        touching = side;
        const along = side === "top" || side === "bottom" ? x : y;
        const now = Date.now();
        if (edge === side && now - time < 800 && Math.abs(along - place) < 120) {
            edge = "";
            Life.knock(screen.name, side, along);
        } else {
            edge = side;
            place = along;
            time = now;
        }
    }

    HoverHandler {
        id: hover
        onPointChanged: {
            if (hovered)
                root.follow(point.position.x, point.position.y);
        }
        onHoveredChanged: {
            if (hovered)
                root.follow(point.position.x, point.position.y);
            else
                root.touching = "";
        }
    }

    component Strip: Item {
        id: strip

        required property string side

        TapHandler {
            onDoubleTapped: point => {
                const place = strip.mapToItem(root, point.position.x, point.position.y);
                Life.knock(root.screen.name, strip.side, strip.side === "bottom" ? place.x : place.y);
            }
        }
    }

    Strip { side: "left"; width: Theme.border; height: parent.height }
    Strip { side: "right"; width: Theme.border; height: parent.height; anchors.right: parent.right }
    Strip { side: "bottom"; width: parent.width; height: Theme.border; anchors.bottom: parent.bottom }
}
