import QtQuick
import qs.components
import qs.config
import qs.mission
import qs.services

Item {
    id: root

    readonly property string title: "Storage and network"
    readonly property string note: ""
    readonly property bool searchable: false

    function speed(bytes: real): string {
        return `${System.size(bytes / 1024)}B/s`;
    }

    Column {
        width: 540
        spacing: 16

        Section { text: "Disks" }
        Repeater {
            model: System.disks

            Column {
                id: disk

                required property var modelData

                width: 540
                spacing: 4

                Gauge {
                    name: disk.modelData.name
                    value: `${System.size(disk.modelData.total - disk.modelData.used)} free of ${System.size(disk.modelData.total)}`
                    level: disk.modelData.used / disk.modelData.total
                    tint: Theme.teal
                    hint: `${System.size(disk.modelData.used)} used, ${(100 * disk.modelData.used / disk.modelData.total).toFixed(1)}%`
                }
                Label {
                    text: `${disk.modelData.device}  ·  ${disk.modelData.type}`
                    font.pixelSize: 11
                    font.weight: Font.Normal
                    color: Theme.textDim
                }
            }
        }
        ActionButton {
            text: "See what takes up space"
            icon: 0xf0349
            onClicked: Apps.run("filelight")
        }
    }

    Column {
        x: 562
        width: parent.width - x
        spacing: 12

        component Traffic: Column {
            id: traffic

            property string name
            property var values
            property color tint

            width: parent.width
            spacing: 6

            Label {
                text: `${traffic.name}  ${root.speed(traffic.values[traffic.values.length - 1] ?? 0)}`
                color: traffic.tint
            }
            Graph {
                width: parent.width
                height: 110
                values: traffic.values
                tint: traffic.tint
                peak: Math.max(100000, ...traffic.values)
                describe: root.speed
            }
        }

        Traffic { name: "Download"; values: System.downloadHistory; tint: Theme.green }
        Traffic { name: "Upload"; values: System.uploadHistory; tint: Theme.orange }

        Section { text: "Interfaces" }
        Repeater {
            model: System.networks.slice(0, 9)

            Item {
                id: network

                required property var modelData

                width: parent.width
                height: 20

                Hint { text: network.modelData.addresses.split(" ").join("\n") || "No address" }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 8
                    height: 8
                    radius: 4
                    color: network.modelData.state === "DOWN" ? Theme.textDim : Theme.green
                }
                Label {
                    x: 18
                    height: parent.height
                    text: network.modelData.name
                    font.pixelSize: 12
                }
                Label {
                    anchors.right: parent.right
                    width: parent.width - 150
                    height: parent.height
                    horizontalAlignment: Text.AlignRight
                    text: network.modelData.addresses.split(" ")[0] || (network.modelData.state === "DOWN" ? "Down" : "")
                    elide: Text.ElideRight
                    font.pixelSize: 12
                    color: Theme.textDim
                }
            }
        }
    }
}
