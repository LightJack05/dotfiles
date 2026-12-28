import QtQuick
import Quickshell
import qs.services

// Pip visiting one of our own windows while that is open. There is only one Pip,
// so it leaves the border for this.
Item {
    id: root

    // The window is open.
    property bool here: false
    property alias edge: puppet.edge
    property alias topic: puppet.topic
    property alias mirror: puppet.mirror
    property alias roomBefore: puppet.roomBefore
    property alias roomAfter: puppet.roomAfter
    property alias puppet: puppet
    property bool sleepy: false

    readonly property bool wanted: here && Life.pip
    readonly property bool hosting: Life.host === root
    // To say on arrival
    property string greeting: ""

    onWantedChanged: {
        if (wanted) {
            Life.host = root;
            come.restart();
        } else if (hosting) {
            Life.host = null;
        }
    }
    onHostingChanged: {
        if (hosting)
            return;
        come.stop();
        enter.stop();
        puppet.hush();
        exit.restart();
        greeting = "";
    }
    Component.onDestruction: {
        if (hosting)
            Life.host = null;
    }

    function react(mood: string, time: int, line: string): void {
        if (!hosting || puppet.rise < 0.5)
            return;
        puppet.feel(mood, time);
        if (line)
            puppet.say(line);
    }

    // Once the window has opened
    Timer {
        id: come
        interval: 330
        onTriggered: {
            puppet.reset();
            exit.stop();
            enter.restart();
        }
    }
    SequentialAnimation {
        id: enter
        NumberAnimation { target: puppet; property: "rise"; to: 1; duration: 380; easing.type: Easing.OutBack; easing.overshoot: 2.4 }
        ScriptAction {
            script: {
                puppet.settle();
                if (root.greeting)
                    puppet.say(root.greeting);
                else if (!Notifs.dnd && Math.random() < (Life.clippy ? 0.8 : 0.3))
                    puppet.say(PipLines.pick(root.topic));
                root.greeting = "";
            }
        }
    }
    NumberAnimation { id: exit; target: puppet; property: "rise"; to: 0; duration: 130; easing.type: Easing.InQuad }

    Timer {
        id: quiet
        onTriggered: puppet.held ? restart() : puppet.hush()
    }

    Connections {
        target: Life

        function onVisit(edge: string, hello: string): void {
            if (!root.hosting)
                return;
            if (puppet.rise < 1)
                root.greeting = hello;
            else if (hello)
                puppet.say(hello);
        }
        function onTip(): void {
            if (!root.hosting)
                return;
            const tip = PipLines.tip();
            puppet.say(tip.text, tip.actions);
        }
        function onStartle(): void {
            root.react("surprised", 1800, "");
        }
    }

    PipPuppet {
        id: puppet
        tired: root.sleepy || PipLines.late
        windowAt: Qt.point(root.QsWindow.window?.screen?.x ?? 0, root.QsWindow.window?.screen?.y ?? 0)
        visible: rise > 0
        onSaid: (text, actions) => {
            quiet.interval = 3000 + 55 * text.length + (actions ? 6000 : 0);
            quiet.restart();
        }
        onMenuWanted: feed()
        onDone: hush()
    }
}
