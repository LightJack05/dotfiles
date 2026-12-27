import QtQuick
import qs.config

// Password input. Enter submits, Escape cancels.
Rectangle {
    id: root

    property string placeholder

    signal submitted(secret: string)
    signal cancelled

    width: parent?.width ?? 0
    implicitHeight: 34
    radius: Theme.radiusSmall
    color: Theme.raised
    border.width: 1
    border.color: Theme.accent

    function take(): void {
        input.text = "";
        input.forceActiveFocus();
    }

    TextInput {
        id: input
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        verticalAlignment: TextInput.AlignVCenter
        clip: true
        focus: true
        echoMode: TextInput.Password
        color: Theme.text
        selectionColor: Theme.accent
        font.family: Theme.font
        font.pixelSize: Theme.fontSize

        onAccepted: {
            if (text)
                root.submitted(text);
            text = "";
        }
        Keys.onEscapePressed: root.cancelled()
    }

    Label {
        anchors.fill: input
        visible: input.text === ""
        text: root.placeholder
        color: Theme.textDim
        elide: Text.ElideRight
    }
}
