import QtQuick
import qs.components
import qs.config
import qs.mission
import qs.services

Item {
    id: root

    readonly property string title: "Memory"
    readonly property string note: `${System.size(System.memoryTotal)} installed`
    readonly property bool searchable: true
    property string filter: ""

    readonly property real cached: Math.min(System.memoryCached, System.memoryTotal - System.memoryUsed)
    readonly property var parts: [
        { name: "Programs", size: System.memoryUsed, color: Theme.purple, hint: `Can't be freed without closing programs.\n${System.size(System.memoryShared)} of it is shared between them.` },
        { name: "Cached files", size: cached, color: Theme.accent, hint: "Makes things faster, and is given up as soon as a program needs it." },
        { name: "Free", size: System.memoryTotal - System.memoryUsed - cached, color: Theme.hover, hint: "Not used for anything right now." }
    ]

    Column {
        width: 540
        spacing: 16

        Graph {
            width: parent.width
            height: 190
            values: System.memoryHistory
            tint: Theme.purple
            describe: value => `${(value * 100).toFixed(1)}%, ${System.size(value * System.memoryTotal)}`
        }
        Row {
            width: parent.width
            height: 30
            spacing: 3

            Repeater {
                model: 3

                Rectangle {
                    required property int index
                    readonly property var part: root.parts[index]

                    width: Math.max(4, (540 - 6) * part.size / Math.max(1, System.memoryTotal))
                    height: parent.height
                    radius: 7
                    color: part.color

                    Hint { text: `${parent.part.name}: ${System.size(parent.part.size)}\n${parent.part.hint}` }
                }
            }
        }
        Repeater {
            model: 3

            Item {
                required property int index
                readonly property var part: root.parts[index]

                width: 540
                height: 20

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 10
                    height: 10
                    radius: 5
                    color: parent.part.color
                }
                Label {
                    x: 20
                    height: parent.height
                    text: parent.part.name
                }
                Label {
                    anchors.right: parent.right
                    height: parent.height
                    text: `${System.size(parent.part.size)}   ${Math.round(100 * parent.part.size / Math.max(1, System.memoryTotal))}%`
                    color: Theme.textDim
                }
            }
        }
        Gauge {
            visible: System.swapTotal > 0
            name: "Swap"
            value: `${System.size(System.swapUsed)} of ${System.size(System.swapTotal)}`
            level: System.swapTotal ? System.swapUsed / System.swapTotal : 0
            tint: Theme.pink
        }
        Gauge {
            visible: System.videoTotal > 0
            name: "Video memory"
            value: `${System.size(System.videoUsed)} of ${System.size(System.videoTotal)}`
            level: System.videoTotal ? System.videoUsed / System.videoTotal : 0
            tint: Theme.teal
        }
    }

    DataList {
        x: 562
        width: parent.width - x
        height: parent.height
        filter: root.filter
        columns: [{ title: "PID", width: 58 }, { title: "Memory", width: 50 }, { title: "CPU", width: 54 }]
        actionsWidth: 164
        none: "Measuring…"
        // The largest first
        entries: [...System.processes].sort((a, b) => b.memory - a.memory).map(Entries.process)
    }
}
