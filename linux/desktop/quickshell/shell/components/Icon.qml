import QtQuick
import qs.config

Text {
    // Codepoint in the Nerd Font.
    property int code

    text: String.fromCodePoint(code)
    color: Theme.text
    font.family: Theme.iconFont
    font.pixelSize: 16
    verticalAlignment: Text.AlignVCenter
    textFormat: Text.PlainText

    Behavior on color {
        ColorAnimation { duration: Theme.quick }
    }
}
