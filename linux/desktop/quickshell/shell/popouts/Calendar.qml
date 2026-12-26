import QtQuick
import Quickshell
import qs.components
import qs.config

Column {
    id: root

    property int offset: 0
    readonly property date today: clock.date
    readonly property date month: new Date(today.getFullYear(), today.getMonth() + offset, 1)

    readonly property int cell: 32

    // Monday of the week the month starts in.
    function dayAt(index: int): date {
        const lead = (month.getDay() + 6) % 7;
        return new Date(month.getFullYear(), month.getMonth(), 1 - lead + index);
    }

    function isoWeek(day: date): int {
        const thursday = new Date(day.getFullYear(), day.getMonth(), day.getDate() + 3 - (day.getDay() + 6) % 7);
        const first = new Date(thursday.getFullYear(), 0, 4);
        return 1 + Math.round(((thursday - first) / 86400000 - 3 + (first.getDay() + 6) % 7) / 7);
    }

    spacing: 8

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Item {
        width: grid.width
        height: 28

        Label {
            anchors.verticalCenter: parent.verticalCenter
            x: 8
            text: Qt.formatDate(root.month, "MMMM yyyy")
            font.pixelSize: 15

            TapHandler {
                onTapped: root.offset = 0
            }
        }

        Row {
            anchors.right: parent.right

            IconButton { code: 0xf0141; onClicked: root.offset-- }
            IconButton { code: 0xf0142; onClicked: root.offset++ }
        }
    }

    Grid {
        id: grid
        columns: 8

        Repeater {
            model: ["", "Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]

            Label {
                required property string modelData
                width: root.cell
                height: 24
                horizontalAlignment: Text.AlignHCenter
                text: modelData
                color: Theme.textDim
                font.pixelSize: 11
            }
        }

        Repeater {
            // Six weeks, each led by its week number.
            model: 48

            Rectangle {
                id: day

                required property int index
                readonly property int column: index % 8
                readonly property date date: root.dayAt(Math.floor(index / 8) * 7 + Math.max(0, column - 1))
                readonly property bool isToday: column > 0 && date.toDateString() === root.today.toDateString()

                width: root.cell
                height: 28
                radius: Theme.radiusSmall
                color: isToday ? Theme.accent : "transparent"

                Label {
                    anchors.centerIn: parent
                    text: day.column === 0 ? root.isoWeek(day.date) : day.date.getDate()
                    font.pixelSize: day.column === 0 ? 10 : Theme.fontSize
                    color: day.isToday ? Theme.accentText : day.column === 0 ? Theme.textDim : day.column > 5 ? Theme.pink : Theme.text
                    opacity: day.column === 0 ? 0.6 : day.date.getMonth() === root.month.getMonth() ? 1 : 0.35
                }
            }
        }
    }
}
