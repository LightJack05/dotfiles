import QtQuick
import qs.components
import qs.config
import qs.pickers
import qs.services

// A card that grew over the others to show more. Holds one of the pages in
// details/.
Rectangle {
    id: root

    // File name of the page. Stays while shrinking, which counts as closed.
    property string view: ""
    property bool leaving: false
    readonly property bool open: view !== "" && !leaving
    // How far it has grown, from the card at 0 to everything at 1.
    property real growth: 0

    property rect origin
    // Where it grows to
    property rect area
    readonly property Item page: loader.item

    signal closed

    function show(name: string, from: Item): void {
        const place = from.mapToItem(parent, 0, 0);
        origin = Qt.rect(place.x, place.y, from.width, from.height);
        view = name;
        leaving = false;
        // What it was about is covered now.
        Tips.owner = null;
        System.message = "";
        search.text = "";
        grow.stop();
        grow.to = 1;
        grow.duration = 340;
        grow.easing.type = Easing.OutBack;
        grow.start();
        if (page?.searchable)
            search.forceActiveFocus();
    }

    function back(): void {
        if (!open)
            return;
        leaving = true;
        grow.stop();
        grow.to = 0;
        grow.duration = 180;
        grow.easing.type = Easing.OutCubic;
        grow.start();
        Tips.owner = null;
        closed();
    }

    // Without an animation, for when everything closes.
    function reset(): void {
        grow.stop();
        growth = 0;
        view = "";
        leaving = false;
    }

    NumberAnimation {
        id: grow
        target: root
        property: "growth"
        easing.overshoot: 0.7
        onFinished: {
            if (root.growth === 0)
                root.reset();
        }
    }

    x: origin.x + (area.x - origin.x) * growth
    y: origin.y + (area.y - origin.y) * growth
    width: origin.width + (area.width - origin.width) * growth
    height: origin.height + (area.height - origin.height) * growth
    visible: view !== ""
    radius: 16
    color: Theme.raised
    clip: true

    // Keeps clicks from the cards below.
    MouseArea {
        anchors.fill: parent
    }

    Item {
        id: content

        x: 18
        y: 12
        // Laid out for the full size from the start, so nothing moves around.
        width: root.area.width - 36
        height: root.area.height - 28
        opacity: Math.max(0, Math.min(1, root.growth * 2 - 1))

        IconButton {
            id: arrow
            y: 4
            code: 0xf004d
            onClicked: root.back()
        }
        Label {
            id: title
            anchors.left: arrow.right
            anchors.leftMargin: 10
            height: 36
            text: root.page?.title ?? ""
            font.pixelSize: 17
            font.weight: Font.Bold
        }
        Label {
            anchors.left: title.right
            anchors.leftMargin: 18
            anchors.right: search.visible ? search.left : parent.right
            anchors.rightMargin: 12
            height: 36
            text: System.message || (root.page?.note ?? "")
            color: System.message ? Theme.red : Theme.textDim
            font.pixelSize: 12
            elide: Text.ElideRight
        }
        SearchField {
            id: search
            visible: root.page?.searchable ?? false
            anchors.right: parent.right
            width: 260
            height: 36
            icon: 0xf0349
            placeholder: "Type to filter"
            onTextChanged: {
                if (root.page?.searchable)
                    root.page.filter = text;
            }
            onCancelled: text ? text = "" : root.back()
        }

        Loader {
            id: loader
            y: 50
            width: parent.width
            height: parent.height - y
            source: root.view ? `details/${root.view}.qml` : ""
        }
    }
}
