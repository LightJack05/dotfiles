import QtQuick
import qs.components
import qs.config
import qs.services

Column {
    id: root

    width: 300
    spacing: 6

    Component.onCompleted: Osd.volumeCovers++
    Component.onDestruction: Osd.volumeCovers--

    Header {
        text: "Sound"
        IconButton { code: 0xf0493; onClicked: Apps.run("pavucontrol") }
    }

    component Level: Row {
        id: level

        property bool muted
        property real value
        property int icon
        property int liveIcon: 0xf057e
        property int mutedIcon: 0xf0581

        signal moved(value: real)
        signal muteToggled

        width: root.width
        spacing: 6

        Slider {
            width: parent.width - 80
            value: level.value
            icon: level.icon
            fill: level.muted ? Theme.textDim : Theme.accent
            onMoved: value => level.moved(value)
        }
        Label {
            width: 40
            height: 28
            horizontalAlignment: Text.AlignRight
            text: `${Math.round(level.value * 100)}%`
        }
        IconButton {
            code: level.muted ? level.mutedIcon : level.liveIcon
            onClicked: level.muteToggled()
        }
    }

    Section { text: "Output" }
    Level {
        visible: Audio.available
        value: Audio.volume
        muted: Audio.muted
        icon: Audio.icon
        onMoved: value => Audio.set(value)
        onMuteToggled: Audio.toggleMute()
    }
    Repeater {
        model: Audio.sinks

        Entry {
            required property var modelData
            icon: /bluez/.test(modelData.name) ? 0xf02cb : /hdmi/.test(modelData.name) ? 0xf0379 : 0xf04c3
            title: Audio.label(modelData)
            active: modelData === Audio.sink
            onClicked: Audio.select(modelData)
        }
    }

    Section { text: "Input"; visible: Audio.sources.length > 0 }
    Level {
        visible: Audio.sourceAvailable
        value: Audio.sourceVolume
        muted: Audio.sourceMuted
        icon: Audio.sourceMuted ? 0xf036d : 0xf036c
        liveIcon: 0xf036c
        mutedIcon: 0xf036d
        onMoved: value => Audio.setSource(value)
        onMuteToggled: Audio.toggleSourceMute()
    }
    Repeater {
        model: Audio.sources

        Entry {
            required property var modelData
            icon: /bluez/.test(modelData.name) ? 0xf02ce : 0xf036c
            title: Audio.label(modelData)
            active: modelData === Audio.source
            onClicked: Audio.select(modelData)
        }
    }
}
