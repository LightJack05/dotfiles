import QtQuick
import Quickshell.Services.UPower
import qs.components
import qs.config
import qs.mission
import qs.popouts
import qs.services

Item {
    id: root

    readonly property string title: "Battery and power"
    readonly property string note: ""
    readonly property bool searchable: false

    readonly property UPowerDevice battery: UPower.displayDevice
    // The display device leaves some things out.
    readonly property UPowerDevice cell: UPower.devices.values.find(d => d.isLaptopBattery) ?? battery

    readonly property var facts: [
        { name: "Charge", value: `${battery.energy.toFixed(1)} of ${battery.energyCapacity.toFixed(1)} Wh` },
        { name: battery.state === UPowerDeviceState.Charging ? "Charging with" : "Drawing", value: `${Math.abs(battery.changeRate).toFixed(1)} W` },
        { name: "Health", value: cell.healthSupported ? `${cell.healthPercentage.toFixed(1)}% of its original capacity` : "" },
        { name: "Charge cycles", value: System.batteryCycles > 0 ? `${System.batteryCycles}` : "" },
        { name: "Model", value: cell.model }
    ].filter(f => f.value)

    Column {
        width: 540
        spacing: 16

        Gauge {
            visible: root.battery.isLaptopBattery
            name: `${(root.battery.percentage * 100).toFixed(0)}%`
            value: UPowerDeviceState.toString(root.battery.state)
            level: root.battery.percentage
            tint: Theme.green
            full: true
        }
        Repeater {
            model: root.battery.isLaptopBattery ? root.facts : []

            Item {
                required property var modelData

                width: 540
                height: 20

                Label {
                    height: parent.height
                    text: parent.modelData.name
                    color: Theme.textDim
                }
                Label {
                    anchors.right: parent.right
                    height: parent.height
                    text: parent.modelData.value
                }
            }
        }
        Section {
            visible: root.battery.isLaptopBattery
            text: root.battery.state === UPowerDeviceState.Charging ? "Charging power" : "Power draw"
        }
        Graph {
            visible: root.battery.isLaptopBattery
            width: parent.width
            height: 150
            values: System.powerHistory
            peak: Math.max(15, ...System.powerHistory) * 1.1
            tint: Theme.yellow
            describe: value => `${value.toFixed(1)} W`
        }
    }

    Column {
        x: 562
        width: parent.width - x
        spacing: 12

        Section { text: "Power profile" }
        // The list from the bar, without its headline about the battery
        Power {
            width: parent.width
            headline: false
        }

        Section {
            visible: others.count > 0
            text: "Other devices"
        }
        Repeater {
            id: others

            model: UPower.devices.values.filter(d => !d.isLaptopBattery && d.isPresent && d.type !== UPowerDeviceType.LinePower && d.percentage > 0)

            Gauge {
                required property UPowerDevice modelData

                name: modelData.model || "Device"
                value: `${Math.round(modelData.percentage * 100)}%`
                level: modelData.percentage
                tint: Theme.green
                full: true
            }
        }

        Section { text: "Busiest programs" }
        Repeater {
            model: System.processes.slice(0, 6)

            Item {
                id: program

                required property var modelData

                width: parent.width
                height: 20

                Hint { text: program.modelData.command.slice(0, 200) }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 8
                    height: 8
                    radius: 4
                    color: Theme.heat(program.modelData.cpu / 100)
                }
                Label {
                    x: 18
                    height: parent.height
                    text: program.modelData.name
                    font.pixelSize: 12
                }
                Label {
                    anchors.right: parent.right
                    height: parent.height
                    text: `${program.modelData.cpu.toFixed(1)}%`
                    font.pixelSize: 12
                    color: Theme.textDim
                }
            }
        }
    }
}
