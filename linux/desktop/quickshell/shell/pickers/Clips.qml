import QtQuick
import Quickshell
import Quickshell.Io
import qs.components
import qs.config
import qs.services

// Clipboard history from cliphist.
Item {
    id: root

    property string query: ""
    readonly property string edge: "bottom"
    readonly property bool horizontal: false
    readonly property int icon: 0xf014d
    readonly property string placeholder: "Search clipboard, Shift+Delete removes"

    // For Pip
    readonly property string topic: "clipboard"
    readonly property bool lost: clips.length > 0 && found.length === 0

    // { id, text, name, image } with the newest first.
    property var clips: []
    readonly property var found: Fuzzy.search(query, clips)

    // Thumbnails, in memory only and gone after closing.
    readonly property string cache: `${Quickshell.env("XDG_RUNTIME_DIR")}/quickshell-clips`

    function move(dx: int, dy: int): void {
        list.move(dx + dy);
    }

    function accept(): void {
        const clip = found[list.currentIndex];
        if (!clip)
            return;
        Apps.run(`cliphist decode ${clip.id} | wl-copy`);
        Pickers.open = "";
    }

    function remove(): void {
        const clip = found[list.currentIndex];
        if (!clip)
            return;
        const index = list.currentIndex;
        Quickshell.execDetached(["sh", "-c", 'printf "%s\\t" "$1" | cliphist delete', "sh", clip.id]);
        clips = clips.filter(c => c !== clip);
        // After the list has reset itself.
        Qt.callLater(() => list.select(Math.max(0, Math.min(index, found.length - 1))));
    }

    implicitWidth: 640
    implicitHeight: 400

    Component.onDestruction: Quickshell.execDetached(["sh", "-c", 'rm -rf -- "${XDG_RUNTIME_DIR:?}/quickshell-clips"'])

    Process {
        running: true
        command: ["cliphist", "-preview-width", "300", "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                const clips = [];
                for (const line of text.split("\n")) {
                    const match = line.match(/^(\d+)\t(.*)$/);
                    if (!match)
                        continue;
                    const image = match[2].match(/^\[\[ binary data (.+) (\w+) (\d+)x(\d+) \]\]$/);
                    clips.push({
                        id: match[1],
                        text: match[2].trim(),
                        name: image ? `image ${image[2]}` : match[2].trim().toLowerCase(),
                        image: image ? `${image[3]} × ${image[4]}  ·  ${image[1]}  ·  ${image[2].toUpperCase()}` : ""
                    });
                }
                root.clips = clips;
            }
        }
    }

    ResultList {
        id: list
        height: parent.height
        results: root.found
        key: "id"
        onPicked: root.accept()

        delegate: ResultRow {
            id: entry

            required property var modelData

            height: modelData.image ? 92 : 38

            Label {
                visible: !entry.modelData.image
                x: 12
                width: parent.width - 24
                height: parent.height
                text: entry.modelData.text
                font.weight: Font.Medium
                elide: Text.ElideRight
                maximumLineCount: 1
                color: entry.current ? Theme.accentText : Theme.text
                fades: false
            }

            Loader {
                active: entry.modelData.image !== ""
                anchors.fill: parent

                sourceComponent: Item {
                    Process {
                        id: decode
                        readonly property string file: `${root.cache}/${entry.modelData.id}`
                        running: true
                        command: ["sh", "-c", 'mkdir -p -m 700 "${2%/*}"; [ -s "$2" ] || cliphist decode "$1" > "$2"', "sh", entry.modelData.id, file]
                        onExited: thumbnail.source = "file://" + file
                    }
                    Image {
                        id: thumbnail
                        x: 12
                        anchors.verticalCenter: parent.verticalCenter
                        width: 130
                        height: 76
                        sourceSize: Qt.size(260, 152)
                        fillMode: Image.PreserveAspectFit
                        horizontalAlignment: Image.AlignLeft
                        asynchronous: true
                    }
                    Label {
                        x: 156
                        height: parent.height
                        text: entry.modelData.image
                        color: entry.current ? Theme.accentText : Theme.textDim
                        fades: false
                    }
                }
            }
        }
    }

    Label {
        visible: root.found.length === 0
        anchors.centerIn: parent
        text: root.query ? "Nothing found" : "The clipboard history is empty"
        color: Theme.textDim
    }
}
