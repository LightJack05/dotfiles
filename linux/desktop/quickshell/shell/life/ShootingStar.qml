import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services

// Crosses the sky of an empty workspace now and then.
PanelWindow {
    id: window

    required property ShellScreen modelData

    readonly property bool sky: Life.sparkles && Visibility.shown && Monitors.empty(modelData)
    property point place
    property real progress: 1

    Timer {
        running: window.sky
        interval: 15000
        repeat: true
        onTriggered: {
            interval = 25000 + Math.random() * 45000;
            window.place = Qt.point(60 + Math.random() * (window.modelData.width - 620), 60 + Math.random() * window.modelData.height * 0.35);
            flight.restart();
        }
    }

    NumberAnimation {
        id: flight
        target: window
        property: "progress"
        from: 0
        to: 1
        duration: 900
        easing.type: Easing.InQuad
    }

    screen: modelData
    visible: flight.running
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    mask: Region {}
    WlrLayershell.namespace: "quickshell-life"
    WlrLayershell.layer: WlrLayer.Top
    implicitWidth: 520
    implicitHeight: 230
    anchors.top: true
    anchors.left: true
    margins.left: place.x
    margins.top: place.y

    Rectangle {
        width: 130
        height: 2.5
        radius: 1.25
        x: window.progress * (window.width - width)
        y: 14 + window.progress * 165
        rotation: 22
        opacity: Math.sin(Math.PI * window.progress)
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: "transparent" }
            GradientStop { position: 0.85; color: Theme.text }
            GradientStop { position: 1; color: "white" }
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
            anchors.rightMargin: -3
            width: 7
            height: 7
            radius: 3.5
            color: "white"
        }
    }
}
