import QtQuick
import qs.components
import qs.config
import qs.services

// Pip itself: body, face, moods, touch and speech. Its position is the middle of
// its foot, on the edge it comes out of. Whoever uses it decides when it does.
Item {
    id: root

    // The edge below its foot: bottom, top, left or right
    property string edge: "bottom"
    readonly property int turn: ({ bottom: 0, top: 180, left: 90, right: -90 })[edge]
    readonly property bool upright: edge === "bottom" || edge === "top"
    // How far it is out, from 0 to 1
    property real rise: 0
    property bool present: rise > 0
    // Of the window on the desktop, to know where the pointer is
    property point windowAt
    // Room for the bubble on both sides, and how far touch reaches over the edge
    property real roomBefore: 200
    property real roomAfter: 200
    property real sill: 0

    property string mood: "calm"
    property bool tired: false
    // A mood to stay in, or nothing
    property string mirror: ""
    readonly property string resting: mirror ? mirror : tired ? "sleepy" : "calm"
    // Lines for this place, next to the usual ones
    property string topic: ""

    // Being touched does something else, or nothing
    property bool playing: false
    property bool busy: false

    readonly property bool dancing: Players.playing && !bubble.open && !playing && mood === "calm"
    readonly property bool held: touch.containsMouse || bubble.hovered || bubble.typing
    readonly property bool talking: bubble.open
    readonly property string text: bubble.text
    // In the coordinates of the parent
    readonly property rect touchArea: Qt.rect(x + touch.x, y + touch.y, touch.width, touch.height)
    readonly property rect bubbleArea: bubble.open ? Qt.rect(x + bubble.x, y + bubble.y, bubble.width, bubble.height) : Qt.rect(0, 0, 0, 0)

    signal said(text: string, actions: int)
    signal tagged
    signal menuWanted
    // A button did its work and there is nothing left to say.
    signal done

    property real lids: 1
    property real lookX: 0
    property real lookY: 0
    property int pokes: 0
    property real stroked: 0

    onRestingChanged: {
        if (!calm.running)
            mood = resting;
    }

    // A face for a moment
    function feel(what: string, time: int): void {
        mood = what;
        calm.interval = time;
        calm.restart();
    }
    function reset(): void {
        calm.stop();
        mood = resting === "sleepy" ? "calm" : resting;
        lookX = lookY = 0;
        hush();
    }
    function settle(): void {
        if (!calm.running)
            mood = resting;
    }

    function say(what: string, actions: var): void {
        bubble.show(what, actions ?? []);
        said(what, actions?.length ?? 0);
    }
    function hush(): void {
        bubble.text = "";
    }

    function squeeze(): void {
        squash.restart();
    }
    function hearts(amount: int): void {
        floats.rain(0xf02d1, Theme.pink, amount);
    }
    function confetti(): void {
        floats.rain(0xf1056, Theme.yellow, 7);
    }

    function feed(): void {
        hush();
        cookie.restart();
    }

    function poke(): void {
        pokes = rest.running ? pokes + 1 : 1;
        rest.restart();
        if (pokes === 4) {
            feel("dizzy", 2600);
            say(PipLines.pick("dizzy"));
        } else if (pokes === 1) {
            feel("happy", 1400);
            say(PipLines.pick(topic && Math.random() < 0.6 ? topic : "quips"));
        }
    }
    function stroke(): void {
        stroked = 0;
        feel("love", 2400);
        hearts(5);
        if (!bubble.open)
            say(PipLines.pick("purrs"));
    }

    Timer { id: rest; interval: 700 }
    Timer { id: calm; onTriggered: root.mood = root.resting === "sleepy" && bubble.open ? "calm" : root.resting }

    SequentialAnimation {
        id: squash
        NumberAnimation { target: body; property: "squash"; to: 0.3; duration: 80; easing.type: Easing.OutQuad }
        NumberAnimation { target: body; property: "squash"; to: 0; duration: 750; easing.type: Easing.OutElastic; easing.amplitude: 1.3; easing.period: 0.35 }
    }

    SequentialAnimation {
        id: cookie
        PropertyAction { target: root; property: "mood"; value: "calm" }
        NumberAnimation { target: face; property: "cookie"; from: 1; to: 0; duration: 1500 }
        ScriptAction {
            script: {
                root.feel("love", 2600);
                root.hearts(4);
                root.say(PipLines.pick("cookies"));
            }
        }
    }

    // Two beats a second, as good a guess as any
    SequentialAnimation {
        running: root.present && root.dancing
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
        running: root.present
        interval: 1600
        repeat: true
        onTriggered: {
            interval = 1500 + Math.random() * 2600;
            blink.restart();
            if (root.mood === "sleepy")
                floats.rain(0, Theme.text, 1);
            else if (root.dancing)
                floats.rain(0xf0387, Players.tint, 1);
        }
    }
    SequentialAnimation {
        id: blink
        NumberAnimation { target: root; property: "lids"; to: 0; duration: 60 }
        NumberAnimation { target: root; property: "lids"; to: 1; duration: 100 }
    }

    onPresentChanged: Pointer.watchers += present ? 1 : -1
    Component.onDestruction: {
        if (present)
            Pointer.watchers--;
    }
    Connections {
        target: Pointer
        enabled: root.present

        function onMoved(): void {
            const foot = root.mapToItem(null, 0, 0);
            const angle = root.turn * Math.PI / 180;
            // From its eyes
            const dx = Pointer.x - root.windowAt.x - foot.x - 30 * Math.sin(angle);
            const dy = Pointer.y - root.windowAt.y - foot.y + 30 * Math.cos(angle);
            const far = Math.max(1, Math.hypot(dx, dy));
            const pull = Math.min(1, far / 160) / far;
            // Into Pip's own point of view, which may be sideways
            root.lookX = pull * (Math.cos(angle) * dx + Math.sin(angle) * dy);
            root.lookY = pull * (Math.cos(angle) * dy - Math.sin(angle) * dx);
        }
    }

    Behavior on lookX { NumberAnimation { duration: 160; easing.type: Easing.OutQuad } }
    Behavior on lookY { NumberAnimation { duration: 160; easing.type: Easing.OutQuad } }

    PipBody {
        id: body

        x: -width / 2
        y: -height
        transformOrigin: Item.Bottom
        rotation: root.turn
        rise: root.rise
        perk: touch.containsMouse || root.mood === "surprised" ? 1 : root.mood === "sleepy" || root.mood === "dizzy" ? -1 : 0
        tint: root.mood === "love" ? "#f0a3d6" : root.mood === "sleepy" ? "#9d95e8" : root.mood === "dizzy" ? "#a6d6a0" : "#86a8ff"
        headphones: Players.playing

        Behavior on perk { NumberAnimation { duration: 260; easing.type: Easing.OutBack; easing.overshoot: 3 } }
        Behavior on tint { ColorAnimation { duration: 260 } }

        PipFace {
            id: face
            anchors.fill: parent
            mood: root.mood
            lids: root.lids
            lookX: root.lookX
            lookY: root.lookY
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

        x: root.edge === "left" ? 50 : root.edge === "right" ? -50 : 0
        y: root.edge === "bottom" ? -50 : root.edge === "top" ? 50 : 0
        visible: drift.running

        NumberAnimation { id: drift; target: floats; property: "progress"; from: 0; to: 1; duration: 1500 }

        Repeater {
            model: floats.count

            Icon {
                required property int index
                readonly property real way: 14 + (45 + index * 17 % 30) * floats.progress
                readonly property real aside: floats.count === 1 ? 26 : (index - (floats.count - 1) / 2) * 17 + 5 * Math.sin(7 * floats.progress + index)

                x: (root.edge === "left" ? way : root.edge === "right" ? -way : aside) - width / 2
                y: (root.edge === "bottom" ? -way : root.edge === "top" ? way : aside - 10 * floats.progress) - height / 2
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

        readonly property real out: 62 * root.rise

        x: root.edge === "left" ? -root.sill : root.edge === "right" ? -out : -width / 2
        y: root.edge === "top" ? 0 : root.edge === "bottom" ? -out : -height / 2
        width: root.upright ? 74 : out + root.sill
        height: root.upright ? out + (root.edge === "top" ? 0 : root.sill) : 74
        enabled: root.present
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor

        property point before

        function sweep(way: real): void {
            root.stroked += way;
            if (root.stroked > 260 && root.mood !== "love" && !root.playing && !cookie.running)
                root.stroke();
        }

        onEntered: {
            before = Qt.point(mouseX, mouseY);
            root.stroked = 0;
            if (root.mood === "sleepy")
                root.feel("surprised", 900);
        }
        onPositionChanged: event => {
            sweep(Math.abs(event.x - before.x) + Math.abs(event.y - before.y));
            before = Qt.point(event.x, event.y);
        }
        // Scrolling strokes it too, a notch of the wheel is 120.
        onWheel: event => sweep(Math.abs(event.angleDelta.x) + Math.abs(event.angleDelta.y))
        onClicked: event => {
            root.stroked = 0;
            if (root.busy)
                return;
            if (event.button === Qt.RightButton && !root.playing) {
                root.menuWanted();
                return;
            }
            root.squeeze();
            if (root.playing)
                root.tagged();
            else
                root.poke();
        }
    }

    PipBubble {
        id: bubble

        readonly property real gap: 78

        function within(size: real): real {
            return Math.max(12 - root.roomBefore, Math.min(root.roomAfter - size - 12, -size / 2));
        }

        edge: root.edge
        x: root.edge === "left" ? gap : root.edge === "right" ? -gap - width : within(width)
        y: root.edge === "top" ? gap : root.edge === "bottom" ? -gap - height : within(height)
        tip: root.upright ? -x : -y
        onChosen: action => {
            const before = text;
            const answer = action.run();
            if (answer) {
                root.feel("happy", 1800);
                root.say(answer);
            } else if (text === before) {
                root.done();
            }
        }
    }
}
