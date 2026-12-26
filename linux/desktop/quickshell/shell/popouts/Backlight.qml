import QtQuick
import qs.components
import qs.config
import qs.services

Row {
    spacing: 6

    Component.onCompleted: Osd.brightnessCovers++
    Component.onDestruction: Osd.brightnessCovers--

    Slider {
        width: 220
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
