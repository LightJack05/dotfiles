import QtQuick
import qs.components
import qs.config

// What Pip says, letter by letter, with buttons for what it offers.
Rectangle {
    id: root

    property string text: ""
    // List of { label, run }
    property var actions: []
    // Side of the bubble Pip is on: bottom, top, left or right
    property string edge: "bottom"
    // Where Pip is along that side
    property real tip: 0
    property int letters: 0

    readonly property bool typing: typewriter.running
    readonly property bool hovered: hover.hovered
    readonly property bool open: text !== ""

    signal chosen(action: var)

    function plain(part: string): string {
        return part.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/\n/g, "<br>");
    }

    function show(what: string, offers: var): void {
        text = what;
        actions = offers;
        typewriter.restart();
        pop.restart();
    }

    NumberAnimation {
        id: typewriter
        target: root
        property: "letters"
        from: 0
        to: root.text.length
        duration: 18 * root.text.length
    }
    NumberAnimation {
        id: pop
        target: root
        property: "scale"
        from: 0.6
        to: 1
        duration: Theme.openDuration
        easing.type: Easing.OutBack
        easing.overshoot: 2
    }

    visible: open
    width: Math.max(words.width, buttons.visible ? buttons.width : 0) + 2 * Theme.padding
    height: words.height + (buttons.visible ? buttons.height + 10 : 0) + 20
    radius: Theme.radius
    color: "#1c1f2c"
    border.width: 1
    border.color: Theme.outline
    // Grows out of Pip.
    transformOrigin: ({ bottom: Item.Bottom, top: Item.Top, left: Item.Left, right: Item.Right })[edge]

    HoverHandler { id: hover }

    // The tip pointing at Pip
    Rectangle {
        z: -1
        width: 13
        height: 13
        radius: 2
        rotation: 45
        color: root.color
        x: root.edge === "left" ? -5 : root.edge === "right" ? root.width - 8 : root.tip - width / 2
        y: root.edge === "top" ? -5 : root.edge === "bottom" ? root.height - 8 : root.tip - height / 2
    }

    Text {
        id: words
        x: Theme.padding
        y: 10
        width: Math.min(230, ruler.implicitWidth + 1)
        wrapMode: Text.Wrap
        textFormat: Text.StyledText
        // The rest is there but invisible, so that no word jumps to the next line.
        text: `${root.plain(root.text.slice(0, root.letters))}<font color="#001c1f2c">${root.plain(root.text.slice(root.letters))}</font>`
        color: Theme.text
        font.family: Theme.font
        font.pixelSize: Theme.fontSize
        font.weight: Font.Medium
    }
    Text {
        id: ruler
        visible: false
        text: root.text
        textFormat: Text.PlainText
        font: words.font
    }

    Row {
        id: buttons
        visible: root.actions.length > 0
        x: Theme.padding
        anchors.top: words.bottom
        anchors.topMargin: 10
        spacing: 6

        Repeater {
            model: root.actions

            Rectangle {
                id: button

                required property var modelData
                required property int index

                width: label.implicitWidth + 20
                height: 26
                radius: Theme.radiusSmall
                color: index === 0 ? (over.hovered ? Qt.lighter(Theme.accent, 1.15) : Theme.accent) : over.hovered ? Theme.hover : Theme.raised
                scale: tap.pressed ? 0.92 : 1

                Label {
                    id: label
                    anchors.centerIn: parent
                    text: button.modelData.label
                    font.pixelSize: 12
                    color: button.index === 0 ? Theme.accentText : Theme.text
                }
                HoverHandler { id: over; cursorShape: Qt.PointingHandCursor }
                TapHandler { id: tap; onTapped: root.chosen(button.modelData) }
            }
        }
    }
}
