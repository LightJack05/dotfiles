import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services

// Types the picked emoji into the focused window and copies it.
Item {
    id: root

    property string query: ""
    readonly property string edge: "right"
    readonly property bool horizontal: true
    readonly property int icon: 0xf01f2
    readonly property string placeholder: "Search emojis"

    // Used ones first.
    readonly property var emojis: {
        const uses = Usage.emojis;
        const used = [];
        const rest = [];
        for (const emoji of Emojis.all) {
            const count = uses[emoji.char] ?? 0;
            if (count)
                used.push(Object.assign({ uses: count }, emoji));
            else
                rest.push(emoji);
        }
        return used.sort((a, b) => b.uses - a.uses).concat(rest);
    }
    readonly property var found: Fuzzy.search(query, emojis)

    // For Pip, who makes the face of the selected one
    readonly property string topic: "emoji"
    readonly property bool lost: found.length === 0
    readonly property string mood: {
        const emoji = found[grid.currentIndex];
        const words = emoji ? `${emoji.name} ${emoji.words}`.toLowerCase() : "";
        const moods = {
            dizzy: /dizzy|sick|vomit|nause|dead|skull|knocked|woozy|spiral|ill\b|poison/,
            sleepy: /sleep|tired|zzz|yawn|snor|\bbed\b|night/,
            surprised: /surpris|shock|scream|fear|astonish|gasp|explod|\bomg\b|flushed|boo\b|ghost|scared/,
            love: /heart|love|kiss|hug|adore|romance|valentine|blush/,
            happy: /smil|grin|joy|laugh|happy|party|celebrat|\blol\b|haha|tada|cool|yes\b|thumbs up|star/
        };
        return Object.keys(moods).find(m => moods[m].test(words)) ?? "";
    }

    readonly property int cell: 46
    readonly property int columns: 8

    function move(dx: int, dy: int): void {
        const next = grid.currentIndex + dx + dy * columns;
        if (next >= 0 && next < found.length) {
            grid.gliding = true;
            grid.currentIndex = next;
        }
    }

    function accept(): void {
        const emoji = found[grid.currentIndex];
        if (!emoji)
            return;
        Usage.count("emojis", emoji.char);
        Pickers.open = "";
        Apps.type(emoji.char);
    }

    function remove(): void {}

    implicitWidth: columns * cell
    implicitHeight: 9 * cell + 34

    PointerGate {
        id: gate
    }

    GridView {
        id: grid
        width: parent.width
        height: 9 * root.cell
        clip: true
        cellWidth: root.cell
        cellHeight: root.cell
        boundsBehavior: Flickable.StopAtBounds
        highlightMoveDuration: gliding ? Theme.quick : 0
        highlight: Rectangle {
            radius: Theme.radiusSmall
            color: Theme.accent
        }
        model: ScriptModel {
            values: root.found
            objectProp: "char"
        }

        function reset(): void {
            gliding = false;
            currentIndex = 0;
            positionViewAtBeginning();
        }

        property bool gliding: false

        Connections {
            target: root

            function onFoundChanged(): void { Qt.callLater(grid.reset); }
        }

        delegate: Item {
            id: entry

            required property int index
            required property var modelData

            width: root.cell
            height: root.cell

            Text {
                anchors.centerIn: parent
                text: entry.modelData.char
                font.family: "Noto Color Emoji"
                font.pixelSize: 26
            }
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onPositionChanged: event => {
                    if (gate.moved(this, event))
                        grid.currentIndex = entry.index;
                }
                onClicked: {
                    grid.currentIndex = entry.index;
                    root.accept();
                }
            }
        }
    }

    Label {
        y: grid.height + 8
        width: parent.width
        height: 26
        horizontalAlignment: Text.AlignHCenter
        text: root.found[grid.currentIndex]?.name ?? "Nothing found"
        color: Theme.textDim
        elide: Text.ElideRight
    }
}
