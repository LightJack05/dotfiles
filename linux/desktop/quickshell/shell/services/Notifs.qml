pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Notifications

// Receives notifications and keeps them until they are dismissed.
Singleton {
    id: root

    // Newest first. Toasts are the ones on screen for a moment.
    property var all: []
    readonly property var toasts: all.filter(n => n.toast)

    property bool panelOpen: false
    property int unread: 0
    property alias dnd: settings.dnd

    // A notification popped up.
    signal arrived(critical: bool)

    onArrived: critical => {
        if (critical) {
            Life.light(Theme.red);
            Life.startle();
        }
    }

    function togglePanel(): void {
        panelOpen = !panelOpen;
    }

    function clear(): void {
        for (const notif of [...all])
            notif.notification.dismiss();
    }

    onPanelOpenChanged: {
        unread = 0;
        // The panel shows them already.
        if (panelOpen) {
            for (const notif of toasts)
                notif.toast = false;
        }
    }

    component Notif: QtObject {
        id: notif

        required property Notification notification
        property date time: new Date()
        property bool toast: false
        // The pointer is on the toast.
        property bool held: false
        readonly property bool critical: notification?.urgency === NotificationUrgency.Critical

        function show(): void {
            time = new Date();
            if (root.panelOpen)
                return;
            // An update to a toast on screen is no new notification.
            if (!toast)
                root.unread++;
            toast = !root.dnd || critical;
            count();
            if (toast)
                root.arrived(critical);
        }

        // Critical ones stay until dismissed, the others while pointed at.
        function count(): void {
            if (toast && !held && !critical)
                timer.restart();
            else
                timer.stop();
        }

        onToastChanged: count()
        onHeldChanged: count()
        onCriticalChanged: count()

        readonly property Timer timer: Timer {
            // The app may ask for a time, in milliseconds despite the docs.
            interval: {
                const wanted = notif.notification?.expireTimeout ?? -1;
                return wanted > 0 ? Math.max(2000, Math.min(20000, wanted)) : 6000;
            }
            onTriggered: {
                notif.toast = false;
                // Transient ones are not meant for the history.
                if (notif.notification.transient)
                    notif.notification.expire();
            }
        }

        readonly property Connections changes: Connections {
            target: notif.notification

            // Apps may replace the text of a notification they sent before.
            function onSummaryChanged(): void { Qt.callLater(notif.show); }
            function onBodyChanged(): void { Qt.callLater(notif.show); }

            function onClosed(): void {
                root.all = root.all.filter(n => n !== notif);
                root.unread = Math.min(root.unread, root.all.length);
                notif.destroy();
            }
        }
    }

    Component {
        id: notifComponent
        Notif {}
    }

    NotificationServer {
        keepOnReload: true
        persistenceSupported: true
        bodyMarkupSupported: true
        bodyHyperlinksSupported: true
        imageSupported: true
        actionsSupported: true

        onNotification: notification => {
            notification.tracked = true;
            const notif = notifComponent.createObject(root, { notification });
            root.all = [notif, ...root.all];
            // Old ones come back after reloading the shell.
            if (!notification.lastGeneration)
                notif.show();
        }
    }

    FileView {
        id: file
        path: Quickshell.statePath("notifications.json")
        blockLoading: true
        printErrors: false
        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: settings
            property bool dnd: false
        }
    }

    // Bound in Hyprland as quickshell:notifications.
    GlobalShortcut {
        name: "notifications"
        description: "Notification panel"
        onPressed: root.togglePanel()
    }

    IpcHandler {
        target: "notifications"

        function toggle(): void { root.togglePanel(); }
        function dnd(): void { root.dnd = !root.dnd; }
    }
}
