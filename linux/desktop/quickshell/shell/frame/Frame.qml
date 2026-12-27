import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.bar
import qs.config
import qs.popouts
import qs.services

// Everything the shell draws on one screen. The layer sits below fullscreen
// windows, so those cover it completely.
Scope {
    id: root

    required property ShellScreen modelData

    EdgeSpace { screen: root.modelData; edge: "top"; size: Theme.barHeight }
    EdgeSpace { screen: root.modelData; edge: "bottom"; size: Theme.border }
    EdgeSpace { screen: root.modelData; edge: "left"; size: Theme.border }
    EdgeSpace { screen: root.modelData; edge: "right"; size: Theme.border }

    PopoutState {
        id: popouts
    }

    Connections {
        target: Popouts

        function onToggleRequested(name: string): void {
            if (Monitors.focused === root.modelData.name)
                popouts.toggleByName(name);
        }
    }

    PanelWindow {
        id: window

        screen: root.modelData
        visible: Visibility.shown
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "quickshell"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: popouts.keyboard ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        // Only the bar and the popout take input.
        mask: Region {
            width: window.width
            height: Theme.barHeight

            Region { item: popout }
        }

        // A click anywhere else closes a pinned popout.
        HyprlandFocusGrab {
            windows: [window]
            active: popouts.open && popouts.pinned
            onCleared: popouts.close()
        }

        FrameShape {
            anchors.fill: parent
            screen: root.modelData
            popoutLeft: popout.leftEdge
            popoutRight: popout.rightEdge
            popoutDepth: popout.height
        }

        Bar {
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
            }
            height: Theme.barHeight
            screen: root.modelData
            window: window
            popouts: popouts
        }

        PopoutHost {
            id: popout
            y: Theme.barHeight
            popouts: popouts
            screenWidth: window.width
        }
    }
}
