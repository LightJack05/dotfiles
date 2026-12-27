import QtQuick
import Quickshell.Widgets
import qs.config
import qs.services

// Cover of the current track, or a note.
ClippingRectangle {
    id: root

    radius: Theme.radius
    color: Theme.raised

    Icon {
        anchors.centerIn: parent
        code: 0xf075a
        font.pixelSize: root.width * 0.35
        color: Players.tint
    }
    Image {
        anchors.fill: parent
        source: Players.art
        sourceSize: Qt.size(2 * root.width, 2 * root.height)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }
}
