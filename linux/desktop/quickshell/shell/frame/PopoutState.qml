import QtQuick

// Decides which popout of one screen is open. Hovering opens after a short
// delay, leaving closes after a grace period, clicking pins.
QtObject {
    id: root

    property string current: ""
    property Item anchor: null
    property bool open: false
    property bool pinned: false
    property bool popoutHovered: false
    property var modules: ({})

    property Item hoveredModule: null

    function register(module: Item): void {
        modules[module.popout] = module;
    }

    function show(module: Item): void {
        anchor = module;
        current = module.popout;
        open = true;
    }

    function close(): void {
        openTimer.stop();
        pinned = false;
        open = false;
    }

    function toggle(module: Item): void {
        if (open && pinned && current === module.popout) {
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
            if (!open || current !== hoveredModule.popout)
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
