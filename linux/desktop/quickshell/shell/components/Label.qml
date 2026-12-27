import QtQuick
import qs.config

Text {
    // Fade when the color changes.
    property bool fades: true

    color: Theme.text
    font.family: Theme.font
    font.pixelSize: Theme.fontSize
    font.weight: Font.DemiBold
    font.features: ({ "tnum": 1 })
    verticalAlignment: Text.AlignVCenter
    textFormat: Text.PlainText

    Behavior on color {
        enabled: fades
        ColorAnimation { duration: Theme.quick }
    }
}
