import QtQuick
import qs.components
import qs.config

Rectangle {
    id: root

    property alias icon: icon.code
    property alias text: input.text
    property string placeholder
    // Left and right move in the results instead of the text.
    property bool horizontal: false

    signal moved(dx: int, dy: int)
    signal accepted
    signal removed
    signal cancelled

    function forceActiveFocus(): void {
        input.forceActiveFocus();
    }

    height: 42
    radius: Theme.radiusSmall
    color: Theme.raised

    Icon {
        id: icon
        x: 13
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.accent
        font.pixelSize: 18
    }

    TextInput {
        id: input
        anchors.fill: parent
        anchors.leftMargin: 42
        anchors.rightMargin: 12
        verticalAlignment: TextInput.AlignVCenter
        clip: true
        focus: true
        color: Theme.text
        selectionColor: Theme.accent
        font.family: Theme.font
        font.pixelSize: 16

        Keys.onPressed: event => {
            const control = event.modifiers & Qt.ControlModifier;
            const shift = event.modifiers & Qt.ShiftModifier;
            event.accepted = true;
            if (event.key === Qt.Key_Escape)
                root.cancelled();
            else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                root.accepted();
            else if (event.key === Qt.Key_Down || control && (event.key === Qt.Key_J || event.key === Qt.Key_N))
                root.moved(0, 1);
            else if (event.key === Qt.Key_Up || control && (event.key === Qt.Key_K || event.key === Qt.Key_P))
                root.moved(0, -1);
            else if (event.key === Qt.Key_PageDown)
                root.moved(0, 6);
            else if (event.key === Qt.Key_PageUp)
                root.moved(0, -6);
            else if (event.key === Qt.Key_Tab || root.horizontal && event.key === Qt.Key_Right)
                root.moved(1, 0);
            else if (event.key === Qt.Key_Backtab || root.horizontal && event.key === Qt.Key_Left)
                root.moved(-1, 0);
            else if (event.key === Qt.Key_Delete && shift)
                root.removed();
            else
                event.accepted = false;
        }
    }

    Label {
        anchors.fill: input
        visible: input.text === ""
        text: root.placeholder
        color: Theme.textDim
        font.pixelSize: 16
        font.weight: Font.Normal
    }
}
