import QtQuick

// Decides which popout of one screen is open. Hovering opens after a short
// delay, leaving closes after a grace period, clicking pins.
QtObject {
    id: root

    // File name in popouts/, a key telling several popouts of one kind apart,
    // and the data they show.
    property string current: ""
    property string key: ""
    property var payload: null
    // Middle of the module the popout hangs from.
    property real center: 0
    property bool open: false
    property bool pinned: false
    // The popout has a text field, so it needs the keyboard.
    property bool keyboard: false
    property bool popoutHovered: false
    property var modules: ({})

    property Item hoveredModule: null

    function register(module: Item): void {
        modules[module.popout] = module;
    }

    function show(module: Item): void {
        center = module.mapToItem(null, module.width / 2, 0).x;
        current = module.popout;
        payload = module.payload;
        key = module.popoutKey;
        open = true;
    }

    function close(): void {
        openTimer.stop();
        pinned = false;
        keyboard = false;
        open = false;
    }

    // For popouts: start or stop typing. Typing pins.
    function type(active: bool): void {
        keyboard = active;
        if (active && open)
            pinned = true;
    }

    // The module is going away.
    function forget(module: Item): void {
        if (hoveredModule === module)
            hoveredModule = null;
        if (open && key === module.popoutKey)
            close();
    }

    function toggle(module: Item): void {
        if (open && pinned && key === module.popoutKey) {
            close();
            return;
        }
        openTimer.stop();
        show(module);
        pinned = true;
    }

    function toggleByName(name: string): void {
        if (modules[name])
            toggle(modules[name]);
    }

    function hover(module: Item, hovered: bool): void {
        if (hovered)
            hoveredModule = module;
        else if (hoveredModule === module)
            hoveredModule = null;
        update();
    }

    function update(): void {
        openTimer.stop();
        closeTimer.stop();
        if (pinned)
            return;
        if (hoveredModule) {
            if (!open || key !== hoveredModule.popoutKey)
                openTimer.restart();
        } else if (open && !popoutHovered) {
            closeTimer.restart();
        }
    }

    onPopoutHoveredChanged: update()

    property Timer openTimer: Timer {
        // Moving between modules switches faster than the first opening.
        interval: root.open ? 70 : 130
        onTriggered: {
            if (root.hoveredModule)
                root.show(root.hoveredModule);
        }
    }

    property Timer closeTimer: Timer {
        interval: 260
        onTriggered: root.close()
    }
}
