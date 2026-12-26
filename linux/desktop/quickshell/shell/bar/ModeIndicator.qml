import QtQuick
import qs.components
import qs.config
import qs.services

Label {
    text: Mode.name
    color: {
        switch (Mode.name.split("/")[0]) {
        case "NORMAL": return Theme.accent;
        case "RESIZE": return Theme.green;
        case "MOVE": return Theme.teal;
        case "WORKSPACE": return Theme.pink;
        case "CONFIG": return Theme.orange;
        default: return Theme.yellow;
        }
    }

    onTextChanged: pop.restart()

    NumberAnimation on scale {
        id: pop
        from: 0.8
        to: 1
        duration: Theme.openDuration
        easing.type: Easing.OutBack
        easing.overshoot: 3
    }
}
