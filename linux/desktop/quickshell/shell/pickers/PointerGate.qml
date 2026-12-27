import QtQuick

// Tells real pointer motion from results moving below a resting pointer, which
// must not change the selection.
QtObject {
    property point last
    property bool known: false

    function moved(item: Item, event: MouseEvent): bool {
        const now = item.mapToItem(null, event.x, event.y);
        const moved = known && Math.hypot(now.x - last.x, now.y - last.y) > 1;
        if (!known || moved)
            last = now;
        known = true;
        return moved;
    }
}
