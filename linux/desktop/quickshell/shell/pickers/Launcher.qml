import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.components
import qs.config
import qs.services

// Applications, or a calculator after "=".
Item {
    id: root

    property string query: ""
    readonly property string edge: "center"
    readonly property bool horizontal: false
    readonly property int icon: calculating ? 0xf00ec : 0xf0349
    readonly property string placeholder: "Search apps, or = to calculate"

    // For Pip
    readonly property string topic: "launcher"
    readonly property bool lost: !calculating && found.length === 0
    readonly property string mood: /^(pip|cute|cookie)$/i.test(query) ? "love" : calculating && result ? "happy" : ""

    readonly property bool calculating: query.startsWith("=")
    readonly property string expression: query.slice(1).trim()
    property string result: ""

    readonly property var apps: DesktopEntries.applications.values.filter(e => !e.noDisplay).map(entry => ({
        id: entry.id,
        entry,
        name: entry.name.toLowerCase(),
        words: [entry.genericName, ...entry.keywords].join(" ").toLowerCase(),
        uses: Usage.apps[entry.id] ?? 0
    })).sort((a, b) => b.uses - a.uses || a.name.localeCompare(b.name))
    readonly property var found: calculating ? [] : Fuzzy.search(query, apps)

    readonly property int row: 44

    function move(dx: int, dy: int): void {
        list.move(dx + dy);
    }

    function accept(): void {
        if (calculating) {
            if (!result)
                return;
            Apps.copy(result);
        } else {
            const app = found[list.currentIndex];
            if (!app)
                return;
            Usage.count("apps", app.entry.id);
            if (Life.playful)
                list.currentItem?.leap();
            Apps.launch(app.entry);
        }
        Pickers.open = "";
    }

    function remove(): void {}

    implicitWidth: 540
    implicitHeight: calculating ? 64 : Math.max(1, Math.min(8, found.length)) * row

    onExpressionChanged: {
        if (calculating)
            debounce.restart();
    }

    Timer {
        id: debounce
        interval: 60
        onTriggered: {
            qalc.running = false;
            if (!root.expression) {
                root.result = "";
                return;
            }
            // Plain characters, so the result can be pasted anywhere.
            qalc.command = ["qalc", "-t", "-m", "1000", "-s", "unicode off", "--", root.expression];
            qalc.running = true;
        }
    }

    Process {
        id: qalc
        stdout: StdioCollector {
            onStreamFinished: {
                if (text.trim())
                    root.result = text.trim().split("\n").pop();
            }
        }
    }

    ResultList {
        id: list
        height: parent.height
        visible: !root.calculating
        results: root.found
        key: "id"
        onPicked: root.accept()

        delegate: ResultRow {
            id: entry

            required property var modelData

            function leap(): void { hop.play(); }

            height: root.row

            IconImage {
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                implicitSize: 28
                transform: Hop { id: hop; height: 9 }
                asynchronous: true
                source: {
                    const icon = entry.modelData.entry.icon;
                    return icon.startsWith("/") ? `file://${icon}` : Quickshell.iconPath(icon, "application-x-executable");
                }
            }
            Label {
                id: name
                x: 50
                height: parent.height
                text: entry.modelData.entry.name
                font.pixelSize: 14
                color: entry.current ? Theme.accentText : Theme.text
                fades: false
            }
            Label {
                anchors.left: name.right
                anchors.leftMargin: 10
                anchors.right: parent.right
                anchors.rightMargin: 12
                height: parent.height
                horizontalAlignment: Text.AlignRight
                text: entry.modelData.entry.genericName || entry.modelData.entry.comment
                font.pixelSize: 11
                elide: Text.ElideRight
                color: entry.current ? Theme.accentText : Theme.textDim
                fades: false
            }
        }
    }

    Label {
        visible: !root.calculating && root.found.length === 0
        anchors.centerIn: parent
        text: "No matching apps"
        color: Theme.textDim
    }

    Item {
        visible: root.calculating
        anchors.fill: parent

        Label {
            x: 12
            width: parent.width - 130
            height: parent.height
            text: root.result || "…"
            font.pixelSize: 26
            elide: Text.ElideRight
        }
        Label {
            anchors.right: parent.right
            anchors.rightMargin: 12
            height: parent.height
            visible: root.result !== ""
            text: "Enter to copy"
            font.pixelSize: 11
            color: Theme.textDim
        }
    }
}
