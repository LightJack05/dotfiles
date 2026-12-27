import QtQuick
import qs.components
import qs.config
import qs.services

Column {
    id: root

    width: 270
    spacing: 10

    Component.onCompleted: Osd.brightnessCovers++
    Component.onDestruction: Osd.brightnessCovers--

    Row {
        spacing: 6

        Slider {
            width: root.width - 46
            value: Brightness.value
            icon: Brightness.icon
            fill: Theme.yellow
            onMoved: value => Brightness.set(value)
        }
        Label {
            width: 40
            height: 28
            horizontalAlignment: Text.AlignRight
            text: `${Math.round(Brightness.value * 100)}%`
        }
    }

    // Only with a light sensor.
    Item {
        visible: AutoBrightness.available
        width: root.width
        height: 24

        Label {
            x: 4
            height: parent.height
            text: "Automatic"
        }
        Toggle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            checked: AutoBrightness.active
            onToggled: AutoBrightness.toggle()
        }
    }
}
