import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.components
import qs.config
import qs.services

// On an empty workspace, the bottom border rises and moves to the music.
PanelWindow {
    id: window

    required property ShellScreen modelData

    readonly property bool empty: (Hyprland.monitorFor(modelData)?.activeWorkspace?.toplevels.values.length ?? 1) === 0
    readonly property bool wanted: Players.wave && Players.playing && empty && Visibility.shown

    onVisibleChanged: {
        Spectrum.watchers += visible ? 1 : -1;
        Spectrum.smoothWatchers += visible ? 1 : -1;
    }
    Component.onDestruction: {
        if (visible) {
            Spectrum.watchers--;
            Spectrum.smoothWatchers--;
        }
    }

    Reveal {
        id: rise
        target: window.wanted ? 1 : 0
        openDuration: 600
    }

    screen: modelData
    visible: wanted || rise.value > 0
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    mask: Region {}
    WlrLayershell.namespace: "quickshell"
    // Not on the wallpaper's layers: the blur of the whole shell is made from
    // those and would have to be redone for every frame.
    WlrLayershell.layer: WlrLayer.Top
    implicitHeight: 250

    anchors {
        bottom: true
        left: true
        right: true
    }

    Seam {
        id: seam
        screen: window.modelData
        spans: window.visible ? [{ edge: "bottom", from: 0, to: window.modelData.width }] : []
    }

    Shape {
        id: shape

        readonly property real ground: height - Theme.border

        // Low notes in the middle, high ones towards the corners.
        readonly property string crest: {
            const levels = Spectrum.levels;
            const all = [...levels].reverse().concat(levels);
            const left = Theme.border + Theme.radius;
            const step = (width - 2 * left) / (all.length - 1);
            // One pixel up, so that the line stays off the border.
            const y = i => ground - 1 - all[i] * 220 * rise.value * Math.sin(Math.PI * i / (all.length - 1)) ** 0.6;
            let path = `M ${left} ${ground} `;
            // Curves through the middle between two points are smooth.
            for (let i = 0; i < all.length - 1; i++)
                path += `Q ${left + i * step} ${y(i).toFixed(1)} ${left + (i + 0.5) * step} ${((y(i) + y(i + 1)) / 2).toFixed(1)} `;
            return path + `L ${width - left} ${ground}`;
        }

        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeWidth: -1
            fillGradient: LinearGradient {
                y1: shape.ground - 200
                y2: shape.ground
                GradientStop { position: 0; color: Qt.alpha(Players.tint, 0.75) }
                GradientStop { position: 1; color: Theme.frame }
            }
            PathSvg { path: shape.crest + " Z" }
        }
        ShapePath {
            fillColor: "transparent"
            strokeColor: Qt.alpha(Players.tint, 0.9)
            strokeWidth: 1.5
            PathSvg { path: shape.crest }
        }
    }
}
