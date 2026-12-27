import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import qs.config

Row {
    id: root

    required property QsWindow window

    spacing: 2

    Repeater {
        model: SystemTray.items

        Item {
            id: entry

            required property SystemTrayItem modelData

            function openMenu(): void {
                const position = entry.mapToItem(null, 0, entry.height);
                modelData.display(root.window, position.x, position.y);
            }

            width: 26
            height: root.height

            Rectangle {
                anchors.fill: parent
                anchors.topMargin: 4
                anchors.bottomMargin: 4
                radius: Theme.radiusSmall
                color: area.containsMouse ? Theme.hover : "transparent"
            }

            IconImage {
                anchors.centerIn: parent
                implicitSize: 16
                source: entry.modelData.icon
            }

            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                onClicked: event => {
                    if (event.button === Qt.MiddleButton)
                        entry.modelData.secondaryActivate();
                    else if (event.button === Qt.RightButton || entry.modelData.onlyMenu)
                        entry.openMenu();
                    else
                        entry.modelData.activate();
                }
            }
        }
    }
}
