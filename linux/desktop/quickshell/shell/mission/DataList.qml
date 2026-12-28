import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services

// Table of things one can act on. Every entry is
// { key, name, detail, color, hint, cells: [text],
//   actions: [{ text, icon, hint, danger, run }] }.
Item {
    id: root

    property var entries: []
    // { title, width } for the cells
    property var columns: []
    property string filter: ""
    property string none: "Nothing here"

    readonly property var found: {
        const words = filter.toLowerCase().split(/\s+/).filter(w => w);
        return entries.filter(e => words.every(w => `${e.name} ${e.detail}`.toLowerCase().includes(w)));
    }
    // Rows are kept by their key, so they look up what belongs to it.
    readonly property var byKey: {
        const map = {};
        for (const entry of found)
            map[entry.key] = entry;
        return map;
    }

    property int actionsWidth: 250

    Row {
        id: titles
        visible: root.columns.length > 0
        anchors.right: parent.right
        anchors.rightMargin: root.actionsWidth + 12
        height: 20
        spacing: 14

        Repeater {
            model: root.columns

            Label {
                required property var modelData
                width: modelData.width
                horizontalAlignment: Text.AlignRight
                text: modelData.title
                font.pixelSize: 11
                color: Theme.textDim
            }
        }
    }

    ListView {
        id: list
        anchors.fill: parent
        anchors.topMargin: titles.visible ? 24 : 0
        clip: true
        spacing: 6
        boundsBehavior: Flickable.StopAtBounds

        model: ScriptModel {
            values: root.found.map(e => e.key)
        }

        delegate: Rectangle {
            id: row

            required property string modelData
            readonly property var entry: root.byKey[modelData] ?? null

            width: ListView.view.width
            height: 46
            radius: 10
            color: pointed.hovered ? Theme.hover : Theme.raised

            Behavior on color {
                ColorAnimation { duration: Theme.quick }
            }

            HoverHandler {
                id: pointed
            }

            Rectangle {
                id: dot
                x: 14
                anchors.verticalCenter: parent.verticalCenter
                width: 9
                height: 9
                radius: 4.5
                color: row.entry?.color ?? Theme.textDim
            }
            Item {
                anchors.left: dot.right
                anchors.leftMargin: 12
                anchors.right: cells.left
                anchors.rightMargin: 12
                height: parent.height

                Hint { text: row.entry?.hint ?? "" }

                Column {
                    width: parent.width
                    anchors.verticalCenter: parent.verticalCenter

                    Label {
                        width: parent.width
                        text: row.entry?.name ?? ""
                        elide: Text.ElideRight
                    }
                    Label {
                        width: parent.width
                        visible: text !== ""
                        text: row.entry?.detail ?? ""
                        elide: Text.ElideRight
                        font.pixelSize: 11
                        font.weight: Font.Normal
                        color: Theme.textDim
                    }
                }
            }
            Row {
                id: cells
                anchors.right: parent.right
                anchors.rightMargin: root.actionsWidth + 12
                height: parent.height
                spacing: 14

                Repeater {
                    model: root.columns.length

                    Label {
                        required property int index
                        width: root.columns[index].width
                        height: parent.height
                        horizontalAlignment: Text.AlignRight
                        text: row.entry?.cells?.[index] ?? ""
                        elide: Text.ElideRight
                        font.pixelSize: 12
                    }
                }
            }
            Row {
                anchors.right: parent.right
                anchors.rightMargin: 9
                anchors.verticalCenter: parent.verticalCenter
                spacing: 6

                Repeater {
                    // By count, so that new readings don't take a button away while
                    // it asks for confirmation.
                    model: row.entry?.actions?.length ?? 0

                    ActionButton {
                        required property int index
                        readonly property var action: row.entry?.actions?.[index] ?? null

                        text: action?.text ?? ""
                        icon: action?.icon ?? 0
                        hint: action?.hint ?? ""
                        danger: action?.danger ?? false
                        busy: System.busy[row.modelData] ?? false
                        onClicked: action.run()
                    }
                }
            }
        }
    }

    Label {
        anchors.centerIn: parent
        visible: root.found.length === 0
        text: root.filter ? "Nothing found" : root.none
        color: Theme.textDim
    }
}
