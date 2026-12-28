import QtQuick
import qs.components
import qs.config

// Button of a list entry. Dangerous ones ask once more before they act.
Rectangle {
    id: root

    property string text
    property int icon
    property string hint
    property bool danger: false
    property bool busy: false

    property bool asking: false

    signal clicked

    implicitWidth: content.width + 20
    implicitHeight: 28
    radius: Theme.radiusSmall
    opacity: busy ? 0.4 : 1
    enabled: !busy
    color: asking ? Theme.red : hover.hovered ? (danger ? Qt.alpha(Theme.red, 0.35) : Theme.accent) : Theme.hover
    scale: tap.pressed ? 0.93 : 1

    readonly property color ink: asking || hover.hovered && !danger ? Theme.accentText : Theme.text

    Behavior on color {
        ColorAnimation { duration: Theme.quick }
    }
    Behavior on implicitWidth {
        NumberAnimation { duration: Theme.quick; easing.type: Easing.OutCubic }
    }

    Hint { text: root.hint }

    Row {
        id: content
        anchors.centerIn: parent
        height: parent.height
        spacing: 6

        Icon {
            height: parent.height
            visible: root.icon > 0
            code: root.icon
            font.pixelSize: 14
            color: root.ink
        }
        Label {
            height: parent.height
            visible: text !== ""
            text: root.asking ? "Sure?" : root.text
            font.pixelSize: 12
            color: root.ink
        }
    }

    Timer {
        id: patience
        interval: 3000
        onTriggered: root.asking = false
    }

    HoverHandler {
        id: hover
        cursorShape: Qt.PointingHandCursor
        onHoveredChanged: {
            if (!hovered)
                root.asking = false;
        }
    }
    TapHandler {
        id: tap
        gesturePolicy: TapHandler.ReleaseWithinBounds
        onTapped: {
            if (root.danger && !root.asking) {
                root.asking = true;
                patience.restart();
                return;
            }
            root.asking = false;
            root.clicked();
        }
    }
}
