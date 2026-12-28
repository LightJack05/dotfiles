import QtQuick
import qs.components
import qs.config

// One part of Mission Control. They pop in one after the other.
Rectangle {
    id: root

    property string title
    property string note
    property color noteColor: Theme.textDim
    // Place in the order of appearance.
    property int order: 0
    property bool shown: false
    // Opens details on a click.
    property bool clickable: false

    signal clicked

    default property alias content: body.data

    readonly property alias body: body

    radius: 16
    color: clickable && pointed.hovered ? Theme.hover : Theme.raised
    opacity: 0

    Behavior on color {
        ColorAnimation { duration: Theme.quick }
    }

    HoverHandler {
        id: pointed
        enabled: root.clickable
        cursorShape: Qt.PointingHandCursor
    }
    MouseArea {
        anchors.fill: parent
        enabled: root.clickable
        onClicked: root.clicked()
    }
    scale: 0.9

    onShownChanged: {
        entrance.stop();
        if (shown)
            entrance.start();
    }

    SequentialAnimation {
        id: entrance

        PropertyAction { target: root; property: "opacity"; value: 0 }
        PropertyAction { target: root; property: "scale"; value: 0.9 }
        PauseAnimation { duration: 60 + root.order * 45 }
        ParallelAnimation {
            NumberAnimation { target: root; property: "opacity"; to: 1; duration: 180 }
            NumberAnimation { target: root; property: "scale"; to: 1; duration: Theme.morphDuration; easing.type: Easing.OutBack; easing.overshoot: 1.8 }
        }
    }

    Label {
        id: heading
        x: 16
        y: 12
        visible: text !== ""
        text: root.title
        font.pixelSize: 13
    }
    Label {
        anchors.right: parent.right
        anchors.rightMargin: 16
        anchors.left: heading.right
        anchors.leftMargin: 10
        anchors.baseline: heading.baseline
        horizontalAlignment: Text.AlignRight
        text: root.note
        color: root.noteColor
        font.pixelSize: 11
        elide: Text.ElideRight
    }

    Item {
        id: body
        anchors.fill: parent
        anchors.margins: 16
        anchors.topMargin: root.title ? 40 : 16
    }
}
