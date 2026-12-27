import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Widgets
import qs.components
import qs.config
import qs.services

// One notification. Clicking opens it, the cross or a middle click (tapping with
// three fingers) dismisses it.
Rectangle {
    id: root

    required property var notif
    readonly property Notification notification: notif?.notification ?? null
    property int bodyLines: 3

    // Clicking the notification itself triggers the action called "default".
    readonly property var mainAction: notification?.actions.find(a => a.identifier === "default") ?? null
    readonly property var actions: notification?.actions.filter(a => a.identifier !== "default" && a.text) ?? []

    readonly property string picture: {
        const image = notification?.image ?? "";
        return image.startsWith("/") ? `file://${image}` : image;
    }
    readonly property string appIcon: {
        const icon = notification?.appIcon || DesktopEntries.heuristicLookup(notification?.desktopEntry || notification?.appName || "")?.icon || "";
        if (!icon || /^(file:|image:)/.test(icon))
            return icon;
        return icon.startsWith("/") ? `file://${icon}` : Quickshell.iconPath(icon, true);
    }

    property alias hovered: hover.hovered

    function age(now: date): string {
        const minutes = Math.floor((now - notif.time) / 60000);
        if (minutes < 1)
            return "now";
        if (minutes < 60)
            return `${minutes} min`;
        return Qt.formatDateTime(notif.time, minutes < 720 ? "HH:mm" : "ddd HH:mm");
    }

    implicitHeight: content.implicitHeight + 24
    radius: Theme.radiusSmall
    color: hover.hovered ? Theme.hover : Theme.raised
    border.width: notif?.critical ? 1 : 0
    border.color: Theme.red

    Behavior on color {
        ColorAnimation { duration: Theme.quick }
    }

    HoverHandler {
        id: hover
    }

    // Below the buttons, whose clicks must not count for the card as well.
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        onClicked: event => {
            // Invoking closes the notification by itself.
            if (root.mainAction && event.button === Qt.LeftButton)
                root.mainAction.invoke();
            else
                root.notification?.dismiss();
        }
    }

    ClippingRectangle {
        id: icon
        x: 12
        y: 12
        width: 36
        height: 36
        radius: Theme.radiusSmall
        color: "transparent"

        Icon {
            anchors.centerIn: parent
            visible: root.picture === "" && root.appIcon === ""
            code: root.notif?.critical ? 0xf0028 : 0xf0369
            font.pixelSize: 24
            color: root.notif?.critical ? Theme.red : Theme.accent
        }
        Image {
            anchors.fill: parent
            source: root.picture || root.appIcon
            sourceSize: Qt.size(72, 72)
            fillMode: root.picture ? Image.PreserveAspectCrop : Image.PreserveAspectFit
            asynchronous: true
        }
    }

    Column {
        id: content

        anchors.left: icon.right
        anchors.leftMargin: 12
        anchors.right: parent.right
        anchors.rightMargin: 12
        y: 12
        spacing: 3

        Item {
            width: parent.width
            height: 16

            Label {
                width: parent.width - 70
                text: root.notification?.appName || "Notification"
                font.pixelSize: 11
                color: Theme.textDim
                elide: Text.ElideRight
            }
            Label {
                anchors.right: parent.right
                visible: !hover.hovered
                text: root.notif ? root.age(clock.date) : ""
                font.pixelSize: 11
                color: Theme.textDim
            }
            IconButton {
                anchors.right: parent.right
                anchors.rightMargin: -4
                anchors.verticalCenter: parent.verticalCenter
                visible: hover.hovered
                implicitWidth: 22
                implicitHeight: 22
                code: 0xf0156
                onClicked: root.notification?.dismiss()
            }
        }
        Label {
            width: parent.width
            visible: text !== ""
            text: root.notification?.summary ?? ""
            wrapMode: Text.Wrap
            maximumLineCount: 2
            elide: Text.ElideRight
        }
        Label {
            width: parent.width
            visible: text !== ""
            // Bold, italic and links, but no images, which could be remote.
            textFormat: Text.StyledText
            text: (root.notification?.body ?? "").replace(/<img[^>]*>/gi, "").replace(/\n/g, "<br>")
            linkColor: Theme.accent
            onLinkActivated: link => Apps.run(`xdg-open ${Apps.quote(link)}`)
            font.weight: Font.Normal
            color: Theme.textDim
            wrapMode: Text.Wrap
            maximumLineCount: root.bodyLines
            elide: Text.ElideRight
        }

        Flow {
            width: parent.width
            visible: root.actions.length > 0
            topPadding: 5
            spacing: 6

            Repeater {
                model: root.actions

                Rectangle {
                    id: action

                    required property NotificationAction modelData

                    width: Math.min(name.implicitWidth + 24, 240)
                    height: 28
                    radius: Theme.radiusSmall
                    color: press.hovered ? Theme.accent : Theme.hover

                    Behavior on color {
                        ColorAnimation { duration: Theme.quick }
                    }

                    Label {
                        id: name
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        text: action.modelData.text
                        font.pixelSize: 12
                        elide: Text.ElideRight
                        color: press.hovered ? Theme.accentText : Theme.text
                    }
                    HoverHandler {
                        id: press
                        cursorShape: Qt.PointingHandCursor
                    }
                    TapHandler {
                        // Keeps the click from the card.
                        gesturePolicy: TapHandler.WithinBounds
                        onTapped: action.modelData.invoke()
                    }
                }
            }
        }
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
