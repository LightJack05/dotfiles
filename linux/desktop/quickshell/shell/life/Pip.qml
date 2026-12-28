import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.config
import qs.services

// Pip lives in the frame and peeks out of any side of it. Its eyes follow the
// pointer. Click it for a word of wisdom, stroke it, or right-click for more.
// In Clippy mode it also speaks up by itself.
PanelWindow {
    id: window

    // Side of the screen it comes out of, and the place along it
    property string edge: "bottom"
    property real spot: 300
    readonly property bool upright: edge === "bottom" || edge === "top"
    readonly property real base: edge === "top" ? Theme.barHeight : Theme.border
    // The window stays on the screen, so near a corner Pip isn't in its middle.
    readonly property real origin: {
        const first = upright ? 0 : Theme.barHeight;
        const long = (upright ? screen?.width : screen?.height) ?? 0;
        const size = upright ? implicitWidth : implicitHeight;
        return Math.max(first, Math.min(long - size, spot - size / 2));
    }
    readonly property real inner: spot - origin
    property bool present: false
    // Somebody is waiting at the door.
    property bool called: false
    property real rise: 0
    // Hide and seek: which round it is, and how often it was caught
    property int round: 0
    property int caught: 0
    readonly property int rounds: 5

    // What to do after hiding
    property var next: null

    // Comes out at a side, or anywhere. A knock also tells the screen and place.
    function visit(side: string, then: var, on: var, at: var): void {
        if (present || Life.host)
            return;
        screen = Quickshell.screens.find(s => s.name === (on ?? Monitors.focused)) ?? Quickshell.screens[0];
        const sides = ["bottom", "left", "right", "top"].filter(s => s !== edge);
        edge = side || sides[Math.floor(Math.random() * sides.length)];
        const long = upright ? screen.width : screen.height;
        // The volume shows up in the middle of the bottom, toasts at the top right.
        let place = 0.05 + Math.random() * 0.9;
        if (edge === "bottom" && Math.abs(place - 0.5) < 0.17)
            place += place < 0.5 ? -0.17 : 0.17;
        if (edge === "right")
            place = 0.5 + place / 2;
        if (edge === "top")
            place *= 0.7;
        // Clear of the rounded corners
        spot = Math.max(56 + (upright ? 0 : Theme.barHeight), Math.min(long - 56, at ?? place * long));
        called = at !== undefined;
        puppet.reset();
        next = null;
        present = true;
        enter.then = then ?? null;
        enter.restart();
    }

    function hide(then: var): void {
        if (!present)
            return;
        next = then ?? null;
        stay.stop();
        enter.stop();
        puppet.hush();
        exit.restart();
    }

    function say(text: string, actions: var): void {
        if (!exit.running)
            puppet.say(text, actions);
    }

    function tip(): void {
        const tip = PipLines.tip();
        say(tip.text, [...tip.actions, { label: "Not now", run: () => { window.hide(); return ""; } }].slice(0, 3));
    }

    function menu(): void {
        say("At your service. What will it be?", [
            { label: "Cookie", run: () => { window.feed(); return ""; } },
            { label: "Play", run: () => { window.play(); return ""; } },
            { label: "Tip", run: () => { window.tip(); return ""; } },
            { label: "Shoo", run: () => { window.hide(); return ""; } }
        ]);
    }

    function feed(): void {
        puppet.feed();
        stay.interval = 6000;
        stay.restart();
    }

    function play(): void {
        say(`Hide and seek! Catch me ${rounds} times. Ready?`);
        puppet.feel("happy", 2500);
        caught = 0;
        begin.restart();
    }

    function seek(): void {
        round++;
        if (round > rounds) {
            round = 0;
            const score = caught;
            visit("", () => {
                puppet.feel(score === rounds ? "love" : "happy", 3500);
                score === rounds ? puppet.hearts(7) : puppet.confetti();
                say(score === rounds ? `${score} of ${rounds}! You're faster than my event loop.` : score > 2 ? `${score} of ${rounds}. All tests passed. Well, most.` : `${score} of ${rounds}. I'd blame the latency.`);
            });
            return;
        }
        visit("", () => gone.restart());
    }

    function tagged(): void {
        gone.stop();
        caught++;
        puppet.hearts(3);
        puppet.feel("happy", 900);
        wait.restart();
    }

    function quit(): void {
        round = 0;
        begin.stop();
        gone.stop();
        wait.stop();
        hide();
    }

    Timer { id: begin; interval: 2600; onTriggered: window.hide(() => { window.round = 0; window.seek(); }) }
    // Too slow
    Timer { id: gone; interval: 1500; onTriggered: window.hide(() => window.seek()) }
    Timer { id: wait; interval: 420; onTriggered: window.hide(() => window.seek()) }

    // Leaves when nobody has touched it for a while.
    Timer {
        id: stay
        interval: 6000
        onTriggered: {
            if (puppet.held || window.round > 0)
                restart();
            else
                window.hide();
        }
    }

    // Comes when it likes, more often if there is nothing to disturb.
    Timer {
        running: Life.pip
        interval: 20000
        repeat: true
        onTriggered: {
            const screen = Quickshell.screens.find(s => s.name === Monitors.focused);
            const calm = screen && Monitors.empty(screen);
            interval = (calm ? 25000 : 80000) + Math.random() * (calm ? 45000 : 110000);
            if (!screen || !Visibility.shown || Monitors.covered(screen) || Notifs.panelOpen || Pickers.open !== "")
                return;
            window.visit("", Life.clippy && !Notifs.dnd ? () => window.tip() : null);
        }
    }

    Connections {
        target: Life

        function onStartle(): void {
            const screen = Quickshell.screens.find(s => s.name === Monitors.focused);
            if (!Life.pip || !Visibility.shown || !screen || Monitors.covered(screen))
                return;
            window.visit("right", null);
            if (window.present)
                puppet.feel("surprised", 3000);
        }
        function onVisit(edge: string, hello: string): void {
            window.visit(edge, hello ? () => window.say(hello) : null);
        }
        function onKnock(screen: string, edge: string, place: real): void {
            if (!Life.pip || window.round > 0 || begin.running)
                return;
            if (window.present && !exit.running && window.screen.name === screen && window.edge === edge && Math.abs(window.spot - place) < 100) {
                puppet.squeeze();
                puppet.feel("happy", 1600);
                window.say(PipLines.pick("here"));
                return;
            }
            const come = () => window.visit(edge, () => {
                puppet.feel("happy", 1800);
                window.say(PipLines.pick("answers"));
            }, screen, place);
            if (exit.running)
                window.next = come;
            else if (window.present)
                window.hide(come);
            else
                come();
        }
        function onTip(): void {
            if (window.present)
                window.tip();
            else
                window.visit("", () => window.tip());
        }
        function onPipChanged(): void {
            if (!Life.pip)
                window.quit();
        }
        // It moves in somewhere else.
        function onHostChanged(): void {
            if (Life.host)
                window.quit();
        }
    }

    // First only the ears and eyes, then all of it
    SequentialAnimation {
        id: enter

        property var then: null
        readonly property bool hurry: window.round > 0 || window.called || puppet.mood === "surprised"

        NumberAnimation { target: window; property: "rise"; from: 0; to: enter.hurry ? 1 : 0.62; duration: 300; easing.type: Easing.OutBack; easing.overshoot: 2 }
        PauseAnimation { duration: enter.hurry ? 0 : 650 }
        NumberAnimation { target: window; property: "rise"; to: 1; duration: enter.hurry ? 0 : 300; easing.type: Easing.OutBack; easing.overshoot: 3 }
        ScriptAction {
            script: {
                stay.interval = 6000;
                stay.restart();
                if (!enter.then)
                    puppet.settle();
                enter.then?.();
            }
        }
    }
    SequentialAnimation {
        id: exit
        NumberAnimation { target: window; property: "rise"; to: 0; duration: 220; easing.type: Easing.InBack; easing.overshoot: 1.4 }
        ScriptAction {
            script: {
                window.present = false;
                // The window has to be gone before it can move.
                Qt.callLater(() => window.next?.());
            }
        }
    }

    Seam {
        screen: window.screen
        spans: window.present ? [{ edge: window.edge, from: window.spot - 42, to: window.spot + 42 }] : []
    }

    visible: present
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "quickshell"
    WlrLayershell.layer: WlrLayer.Top
    implicitWidth: 400
    implicitHeight: 300
    anchors {
        top: window.edge !== "bottom"
        bottom: window.edge === "bottom"
        left: window.edge !== "right"
        right: window.edge === "right"
    }
    margins {
        left: window.upright ? window.origin : 0
        top: window.upright ? 0 : window.origin
    }
    // Only Pip and what it says take clicks.
    mask: Region {
        Region {
            x: puppet.touchArea.x
            y: puppet.touchArea.y
            width: puppet.touchArea.width
            height: puppet.touchArea.height
        }
        Region {
            x: puppet.bubbleArea.x
            y: puppet.bubbleArea.y
            width: puppet.bubbleArea.width
            height: puppet.bubbleArea.height
        }
    }

    PipPuppet {
        id: puppet

        readonly property real size: window.upright ? window.width : window.height

        // Its foot stands on the inside of the border.
        x: window.edge === "left" ? window.base : window.edge === "right" ? window.width - window.base : window.inner
        y: window.edge === "bottom" ? window.height - window.base : window.edge === "top" ? window.base : window.inner
        edge: window.edge
        rise: window.rise
        present: window.present
        tired: PipLines.late
        sill: Theme.border
        roomBefore: window.inner
        roomAfter: size - window.inner
        windowAt: {
            const at = window.screen;
            const x = window.edge === "right" ? at.width - window.width : window.upright ? window.origin : 0;
            const y = window.edge === "bottom" ? at.height - window.height : window.upright ? 0 : window.origin;
            return Qt.point(at.x + x, at.y + y);
        }
        playing: window.round > 0
        // Too late once it is on its way out
        busy: exit.running || begin.running || wait.running

        onSaid: (text, actions) => {
            stay.interval = 3000 + 55 * text.length + (actions ? 6000 : 0);
            stay.restart();
        }
        onTagged: window.tagged()
        onMenuWanted: window.menu()
        onDone: {
            if (!exit.running)
                window.hide();
        }
    }
}
