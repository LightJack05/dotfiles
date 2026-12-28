import QtQuick
import qs.components
import qs.config
import qs.mission
import qs.services

Item {
    id: root

    readonly property string title: "Processor"
    readonly property string note: [System.model, `${System.frequency.toFixed(2)} GHz on average`, `load ${System.loads.map(l => l.toFixed(2)).join(", ")}`].join("  ·  ")
    readonly property bool searchable: true
    property string filter: ""

    Column {
        width: 540
        spacing: 12

        Graph {
            width: parent.width
            height: 150
            values: System.cpuHistory
        }
        Grid {
            id: threads

            columns: 8
            spacing: 6

            Repeater {
                model: System.cores.length

                Rectangle {
                    id: thread

                    required property int index
                    readonly property real load: System.cores[index] ?? 0

                    width: (540 - 7 * threads.spacing) / 8
                    height: Math.min(62, 210 / Math.ceil(System.cores.length / 8))
                    radius: 9
                    color: Theme.raised
                    clip: true

                    Hint { text: `Thread ${thread.index}: ${(thread.load * 100).toFixed(1)}%\n${(System.frequencies[thread.index] ?? 0).toFixed(2)} GHz` }

                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: parent.height * thread.load
                        radius: parent.radius
                        color: Qt.alpha(Theme.heat(thread.load), 0.55)

                        Behavior on height {
                            NumberAnimation { duration: 500; easing.type: Easing.OutCubic }
                        }
                    }
                    Column {
                        anchors.centerIn: parent

                        Label {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: `${Math.round(thread.load * 100)}%`
                            font.pixelSize: 14
                        }
                        Label {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: `${(System.frequencies[thread.index] ?? 0).toFixed(1)} GHz`
                            font.pixelSize: 10
                            color: Theme.textDim
                        }
                    }
                }
            }
        }
        Section { text: "Temperatures" }
        Grid {
            columns: 3
            columnSpacing: 18
            rowSpacing: 7

            Repeater {
                model: System.sensors.slice(0, 12)

                Item {
                    required property var modelData

                    width: (540 - 36) / 3
                    height: 18

                    Label {
                        width: parent.width - 48
                        text: parent.modelData.name
                        elide: Text.ElideRight
                        font.pixelSize: 12
                        font.weight: Font.Normal
                        color: Theme.textDim
                    }
                    Label {
                        anchors.right: parent.right
                        text: `${Math.round(parent.modelData.value)} °C`
                        font.pixelSize: 12
                        color: parent.modelData.value > 85 ? Theme.red : Theme.text
                    }
                }
            }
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
        entries: System.processes.map(Entries.process)
    }
}
