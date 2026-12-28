import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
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
    readonly property int turn: ({ bottom: 0, top: 180, left: 90, right: -90 })[edge]

    property bool present: false
    // Somebody is waiting at the door.
    property bool called: false
    property real rise: 0
    property string mood: "calm"
    property real lids: 1
    property real lookX: 0
    property real lookY: 0

    // Hide and seek: which round it is, and how often it was caught
    property int round: 0
    property int caught: 0
    readonly property int rounds: 5

    readonly property bool dancing: Players.playing && !bubble.open && round === 0 && mood === "calm"
    readonly property bool tired: lines.hour >= 23 || lines.hour < 6
    readonly property bool held: touch.containsMouse || bubble.hovered || bubble.typing

    // What to do after hiding
    property var next: null

    // Comes out at a side, or anywhere. A knock also tells the screen and place.
    function visit(side: string, then: var, on: var, at: var): void {
        if (present)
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
        mood = "calm";
        lookX = lookY = 0;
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
        bubble.text = "";
        exit.restart();
    }

    function say(text: string, actions: var): void {
        if (exit.running)
            return;
        bubble.show(text, actions ?? []);
        stay.interval = 3000 + 55 * text.length + (actions?.length ? 6000 : 0);
        stay.restart();
    }

    // A face for a moment
    function feel(what: string, time: int): void {
        mood = what;
        calm.interval = time;
        calm.restart();
    }

    function tip(): void {
        const tip = lines.tip();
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
        bubble.text = "";
        cookie.restart();
        stay.interval = 6000;
        stay.restart();
    }

    function play(): void {
        say(`Hide and seek! Catch me ${rounds} times. Ready?`);
        feel("happy", 2500);
        caught = 0;
        begin.restart();
    }

    function seek(): void {
        round++;
        if (round > rounds) {
            round = 0;
            const score = caught;
            visit("", () => {
                feel(score === rounds ? "love" : "happy", 3500);
                floats.rain(score === rounds ? 0xf02d1 : 0xf1056, score === rounds ? Theme.pink : Theme.yellow, 7);
                say(score === rounds ? `${score} of ${rounds}! You're faster than my event loop.` : score > 2 ? `${score} of ${rounds}. All tests passed. Well, most.` : `${score} of ${rounds}. I'd blame the latency.`);
            });
            return;
        }
        visit("", () => gone.restart());
    }

    function poke(): void {
        squeeze.restart();
        if (round > 0) {
            gone.stop();
            caught++;
            floats.rain(0xf02d1, Theme.pink, 3);
            feel("happy", 900);
            wait.restart();
            return;
        }
        pokes = rest.running ? pokes + 1 : 1;
        rest.restart();
        if (pokes === 4) {
            feel("dizzy", 2600);
            say(lines.pick("dizzy"));
        } else if (pokes === 1) {
            feel("happy", 1400);
            say(lines.pick("quips"));
        }
    }

    function stroke(): void {
        stroked = 0;
        feel("love", 2400);
        floats.rain(0xf02d1, Theme.pink, 5);
        if (!bubble.open)
            say(lines.pick("purrs"));
    }

    property int pokes: 0
    property real stroked: 0

    Timer { id: rest; interval: 700 }
    Timer { id: calm; onTriggered: window.mood = window.tired && !bubble.open ? "sleepy" : "calm" }
    Timer { id: begin; interval: 2600; onTriggered: window.hide(() => { window.round = 0; window.seek(); }) }
    // Too slow
    Timer { id: gone; interval: 1500; onTriggered: window.hide(() => window.seek()) }
    Timer { id: wait; interval: 420; onTriggered: window.hide(() => window.seek()) }

    // Leaves when nobody has touched it for a while.
    Timer {
        id: stay
        interval: 6000
        onTriggered: {
            if (window.held || window.round > 0)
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
            window.feel("surprised", 3000);
        }
        function onVisit(edge: string, hello: string): void {
            window.visit(edge, hello ? () => window.say(hello) : null);
        }
        function onKnock(screen: string, edge: string, place: real): void {
            if (!Life.pip || window.round > 0 || begin.running)
                return;
            if (window.present && !exit.running && window.screen.name === screen && window.edge === edge && Math.abs(window.spot - place) < 100) {
                squeeze.restart();
                window.feel("happy", 1600);
                window.say("I'm right here!");
                return;
            }
            const come = () => window.visit(edge, () => {
                window.feel("happy", 1800);
                window.say(lines.pick("answers"));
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
            if (!Life.pip) {
                window.round = 0;
                begin.stop();
                gone.stop();
                wait.stop();
                window.hide();
            }
        }
    }

    PipLines {
        id: lines
        screen: window.screen
    }

    // First only the ears and eyes, then all of it
    SequentialAnimation {
        id: enter

        property var then: null
        readonly property bool hurry: window.round > 0 || window.called || window.mood === "surprised"

        NumberAnimation { target: window; property: "rise"; from: 0; to: enter.hurry ? 1 : 0.62; duration: 300; easing.type: Easing.OutBack; easing.overshoot: 2 }
        PauseAnimation { duration: enter.hurry ? 0 : 650 }
        NumberAnimation { target: window; property: "rise"; to: 1; duration: enter.hurry ? 0 : 300; easing.type: Easing.OutBack; easing.overshoot: 3 }
        ScriptAction {
            script: {
                stay.interval = 6000;
                stay.restart();
                if (window.mood === "calm" && window.tired && !enter.then)
                    window.mood = "sleepy";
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

    SequentialAnimation {
        id: squeeze
        NumberAnimation { target: body; property: "squash"; to: 0.3; duration: 80; easing.type: Easing.OutQuad }
        NumberAnimation { target: body; property: "squash"; to: 0; duration: 750; easing.type: Easing.OutElastic; easing.amplitude: 1.3; easing.period: 0.35 }
    }

    SequentialAnimation {
        id: cookie
        PropertyAction { target: window; property: "mood"; value: "calm" }
        NumberAnimation { target: face; property: "cookie"; from: 1; to: 0; duration: 1500 }
        ScriptAction {
            script: {
                window.feel("love", 2600);
                floats.rain(0xf02d1, Theme.pink, 4);
                window.say("Accept all cookies? Always.");
            }
        }
    }

    // Two beats a second, as good a guess as any
    SequentialAnimation {
        running: window.present && window.dancing
        loops: Animation.Infinite
        onRunningChanged: {
            if (!running)
                body.hop = 0;
        }
        NumberAnimation { target: body; property: "hop"; to: 5; duration: 160; easing.type: Easing.OutQuad }
        NumberAnimation { target: body; property: "hop"; to: 0; duration: 160; easing.type: Easing.InQuad }
        PauseAnimation { duration: 180 }
    }

    Timer {
        running: window.present
        interval: 1600
        repeat: true
        onTriggered: {
            interval = 1500 + Math.random() * 2600;
            blink.restart();
            if (window.mood === "sleepy")
                floats.rain(0, Theme.text, 1);
            else if (window.dancing)
                floats.rain(0xf0387, Players.tint, 1);
        }
    }
    SequentialAnimation {
        id: blink
        NumberAnimation { target: window; property: "lids"; to: 0; duration: 60 }
        NumberAnimation { target: window; property: "lids"; to: 1; duration: 100 }
    }

    // Where the pointer is, as Pip only gets to know when it is above the window.
    Timer {
        running: window.present
        interval: 100
        repeat: true
        onTriggered: pointer.connected = true
    }
    Socket {
        id: pointer
        path: Hyprland.requestSocketPath
        onConnectedChanged: {
            if (connected) {
                write("cursorpos");
                flush();
            }
        }
        parser: SplitParser {
            splitMarker: ""
            onRead: data => {
                pointer.connected = false;
                const [x, y] = data.split(",").map(Number);
                window.watch(x - window.screen.x, y - window.screen.y);
            }
        }
    }

    function watch(x: real, y: real): void {
        if (isNaN(x) || isNaN(y))
            return;
        const dx = x - (edge === "left" ? 30 : edge === "right" ? screen.width - 30 : spot);
        const dy = y - (edge === "top" ? base + 30 : edge === "bottom" ? screen.height - 30 : spot);
        const far = Math.max(1, Math.hypot(dx, dy));
        const pull = Math.min(1, far / 160) / far;
        // Into Pip's own point of view, which may be sideways
        const angle = turn * Math.PI / 180;
        lookX = pull * (Math.cos(angle) * dx + Math.sin(angle) * dy);
        lookY = pull * (Math.cos(angle) * dy - Math.sin(angle) * dx);
    }

    Behavior on lookX { NumberAnimation { duration: 160; easing.type: Easing.OutQuad } }
    Behavior on lookY { NumberAnimation { duration: 160; easing.type: Easing.OutQuad } }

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
        Region { item: touch }
        Region {
            x: bubble.x
            y: bubble.y
            width: bubble.open ? bubble.width : 0
            height: bubble.open ? bubble.height : 0
        }
    }

    PipBody {
        id: body

        // Its foot stands on the inside of the border.
        x: (window.edge === "left" ? window.base : window.edge === "right" ? window.width - window.base : window.inner) - width / 2
        y: (window.edge === "bottom" ? window.height - window.base : window.edge === "top" ? window.base : window.inner) - height
        transformOrigin: Item.Bottom
        rotation: window.turn
        rise: window.rise
        perk: touch.containsMouse || window.mood === "surprised" ? 1 : window.mood === "sleepy" || window.mood === "dizzy" ? -1 : 0
        tint: window.mood === "love" ? "#f0a3d6" : window.mood === "sleepy" ? "#9d95e8" : window.mood === "dizzy" ? "#a6d6a0" : "#86a8ff"
        headphones: Players.playing

        Behavior on perk { NumberAnimation { duration: 260; easing.type: Easing.OutBack; easing.overshoot: 3 } }
        Behavior on tint { ColorAnimation { duration: 260 } }

        PipFace {
            id: face
            anchors.fill: parent
            mood: window.mood
            lids: window.lids
            lookX: window.lookX
            lookY: window.lookY
            talking: bubble.typing
        }
    }

    // Hearts, notes and snores drifting away from the edge
    Item {
        id: floats

        property int code: 0
        property color tint
        property real progress: 1
        property int count: 0

        function rain(what: int, color: color, amount: int): void {
            code = what;
            tint = color;
            count = amount;
            drift.restart();
        }

        x: window.edge === "left" ? window.base + 50 : window.edge === "right" ? window.width - window.base - 50 : window.inner
        y: window.edge === "bottom" ? window.height - window.base - 50 : window.edge === "top" ? window.base + 50 : window.inner
        visible: drift.running

        NumberAnimation { id: drift; target: floats; property: "progress"; from: 0; to: 1; duration: 1500 }

        Repeater {
            model: floats.count

            Icon {
                required property int index
                readonly property real way: 14 + (45 + index * 17 % 30) * floats.progress
                readonly property real aside: floats.count === 1 ? 26 : (index - (floats.count - 1) / 2) * 17 + 5 * Math.sin(7 * floats.progress + index)

                x: (window.edge === "left" ? way : window.edge === "right" ? -way : aside) - width / 2
                y: (window.edge === "bottom" ? -way : window.edge === "top" ? way : aside - 10 * floats.progress) - height / 2
                text: floats.code ? String.fromCodePoint(floats.code) : "z"
                font.family: floats.code ? Theme.iconFont : Theme.font
                font.weight: Font.Bold
                font.pixelSize: 13 + index * 5 % 8
                color: floats.tint
                opacity: Math.min(1, 5 * floats.progress) * (1 - floats.progress * floats.progress)
            }
        }
    }

    MouseArea {
        id: touch

        readonly property real out: 62 * window.rise

        x: window.edge === "left" ? 0 : window.edge === "right" ? window.width - width : window.inner - width / 2
        y: window.edge === "top" ? window.base : window.edge === "bottom" ? window.height - height : window.inner - height / 2
        width: window.upright ? 74 : out + Theme.border
        height: window.upright ? out + (window.edge === "top" ? 0 : Theme.border) : 74
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor

        property point before

        onEntered: {
            before = Qt.point(mouseX, mouseY);
            window.stroked = 0;
            if (window.mood === "sleepy")
                window.feel("surprised", 900);
        }
        onPositionChanged: event => {
            window.stroked += Math.abs(event.x - before.x) + Math.abs(event.y - before.y);
            before = Qt.point(event.x, event.y);
            if (window.stroked > 260 && window.mood !== "love" && window.round === 0 && !cookie.running)
                window.stroke();
        }
        onClicked: event => {
            window.stroked = 0;
            // Too late once it is on its way out
            if (exit.running || begin.running || wait.running)
                return;
            if (event.button === Qt.RightButton && window.round === 0)
                window.menu();
            else
                window.poke();
        }
    }

    PipBubble {
        id: bubble

        readonly property real gap: window.base + 78

        edge: window.edge
        x: window.edge === "left" ? gap : window.edge === "right" ? window.width - gap - width : Math.max(12, Math.min(window.width - width - 12, window.inner - width / 2))
        tip: window.inner - (window.upright ? x : y)
        y: window.edge === "top" ? gap : window.edge === "bottom" ? window.height - gap - height : Math.max(12, Math.min(window.height - height - 12, window.inner - height / 2))
        onChosen: action => {
            const before = text;
            const answer = action.run();
            if (answer) {
                window.feel("happy", 1800);
                window.say(answer);
            } else if (text === before && !exit.running) {
                window.hide();
            }
        }
    }
}
