import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services

// Invisible window that keeps applications off one screen edge.
PanelWindow {
    required property string edge
    required property int size

    WlrLayershell.namespace: "quickshell-space"
    visible: Visibility.shown
    color: "transparent"
    mask: Region {}
    exclusiveZone: size
    implicitWidth: 1
    implicitHeight: 1

    anchors {
        top: edge !== "bottom"
        bottom: edge !== "top"
        left: edge !== "right"
        right: edge !== "left"
    }
}
