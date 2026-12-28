import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.UPower
import Quickshell.Wayland
import qs.components
import qs.config
import qs.life
import qs.notifications
import qs.services

// A big panel that drops from the middle of the bar: how the machine is doing,
// what is running, and the quick settings.
PanelWindow {
    id: window

    property bool open: false

    readonly property bool covered: Monitors.covered(screen) || !Visibility.shown
    readonly property int topEdge: covered ? 0 : Theme.barHeight

    readonly property int boxWidth: 1200
    readonly property int boxHeight: 752
    // Smaller on small screens
    readonly property real shrink: Math.min(1, (width - 40) / boxWidth, (height - topEdge - 30) / boxHeight)

    onOpenChanged: {
        // It has both sliders itself.
        Osd.volumeCovers += open ? 1 : -1;
        Osd.brightnessCovers += open ? 1 : -1;
        if (open) {
            if (!visible)
                screen = Quickshell.screens.find(s => s.name === Monitors.focused) ?? Quickshell.screens[0];
            detail.reset();
            Tips.owner = null;
            keys.forceActiveFocus();
            rocket.launch();
        }
    }
    onVisibleChanged: System.watchers += visible ? 1 : -1

    // Bound in Hyprland as quickshell:mission-control.
    GlobalShortcut {
        name: "mission-control"
        description: "Mission Control"
        onPressed: window.open = !window.open
    }
    IpcHandler {
        target: "mission-control"

        function toggle(): void { window.open = !window.open; }
    }

    Reveal {
        id: reveal
        target: window.open ? window.boxHeight * window.shrink : 0
        settle: 340
        openDuration: 380
        // The full bounce would shoot far on something this tall.
        overshoot: 0.8
    }

    visible: open || reveal.value > 0
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "quickshell"
    WlrLayershell.layer: WlrLayer.Overlay
    // Until it is gone, not only while open: when a visible layer gives up the
    // keyboard, Hyprland goes back to the last window, whatever workspace it is on.
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    MouseArea {
        id: keys
        anchors.fill: parent
        focus: true
        onClicked: window.open = false
        Keys.onEscapePressed: detail.open ? detail.back() : window.open = false
    }

    Bump {
        anchors.fill: parent
        screen: window.screen
        edge: "top"
        base: window.topEdge
        center: width / 2
        length: window.boxWidth * window.shrink
        depth: reveal.value
        wobble: reveal.wobble
    }

    Item {
        id: box

        x: (parent.width - width * scale) / 2
        y: window.topEdge + reveal.value - height * scale
        width: window.boxWidth
        height: window.boxHeight
        scale: window.shrink
        transformOrigin: Item.TopLeft

        // Clicks on the panel don't close it.
        MouseArea {
            anchors.fill: parent
        }

        Item {
            id: header
            x: 24
            y: 16
            width: parent.width - 48
            height: 40

            Icon {
                id: emblem
                height: parent.height
                code: 0xf14de
                font.pixelSize: 24
                color: Theme.accent
            }
            Label {
                id: name
                anchors.left: emblem.right
                anchors.leftMargin: 12
                height: parent.height
                text: "MISSION CONTROL"
                font.pixelSize: 18
                font.weight: Font.Bold
                font.letterSpacing: 3
            }

            Rectangle {
                readonly property bool nominal: System.issues.length === 0

                anchors.left: name.right
                anchors.leftMargin: 22
                anchors.verticalCenter: parent.verticalCenter
                width: status.width + 38
                height: 26
                radius: 13
                color: Qt.alpha(light.color, 0.16)

                Hint { text: System.failed.map(s => `${s.name} failed`).join("\n") }

                Rectangle {
                    id: light
                    x: 12
                    anchors.verticalCenter: parent.verticalCenter
                    width: 8
                    height: 8
                    radius: 4
                    color: parent.nominal ? Theme.green : Theme.yellow

                    SequentialAnimation on opacity {
                        running: window.visible
                        loops: Animation.Infinite
                        NumberAnimation { to: 0.3; duration: 900; easing.type: Easing.InOutSine }
                        NumberAnimation { to: 1; duration: 900; easing.type: Easing.InOutSine }
                    }
                }
                Label {
                    id: status
                    x: 28
                    height: parent.height
                    text: parent.nominal ? "All systems nominal" : System.issues.join("  ·  ")
                    font.pixelSize: 12
                    color: light.color
                }
            }

            Row {
                anchors.right: parent.right
                height: parent.height
                spacing: 10

                Label {
                    height: parent.height
                    text: "Mission time"
                    font.pixelSize: 12
                    color: Theme.textDim
                }
                Label {
                    id: missionTime
                    height: parent.height

                    Hint { text: `Running since ${Qt.formatDateTime(new Date(Date.now() - System.uptime * 1000), "dddd, d MMMM, HH:mm")}` }

                    // Uptime, like in a launch
                    text: {
                        const s = Math.floor(System.uptime);
                        const two = n => String(n).padStart(2, "0");
                        const days = Math.floor(s / 86400);
                        return `T+ ${days ? days + "d " : ""}${two(Math.floor(s / 3600) % 24)}:${two(Math.floor(s / 60) % 60)}:${two(s % 60)}`;
                    }
                    font.pixelSize: 18
                    font.weight: Font.Bold
                }
            }
        }

        Item {
            id: pods
            width: parent.width
            height: parent.height
            opacity: 1 - Math.min(1, detail.growth * 1.6)
            enabled: !detail.open

            // Left: load over time
            Pod {
                id: cpu
                clickable: true
                onClicked: detail.show("Processor", cpu)
                x: 20
                y: 68
                width: 300
                height: 212
                order: 0
                shown: window.open
                title: "Processor"
                note: System.model

                Graph {
                    width: parent.width
                    height: 96
                    values: System.cpuHistory
                }
                Row {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 48

                    Repeater {
                        model: System.cores.length

                        Item {
                            id: thread

                            required property int index

                            width: parent.width / System.cores.length
                            height: parent.height

                            Hint { text: `Thread ${thread.index}: ${((System.cores[thread.index] ?? 0) * 100).toFixed(1)}%\n${(System.frequencies[thread.index] ?? 0).toFixed(2)} GHz` }

                            Rectangle {
                                anchors.fill: parent
                                anchors.margins: 1
                                radius: 3
                                color: Theme.raised
                            }
                            Rectangle {
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 1
                                x: 1
                                width: parent.width - 2
                                height: Math.max(3, (parent.height - 2) * (System.cores[thread.index] ?? 0))
                                radius: 3
                                color: Theme.heat(System.cores[thread.index] ?? 0)

                                Behavior on height {
                                    NumberAnimation { duration: 500; easing.type: Easing.OutCubic }
                                }
                            }
                        }
                    }
                }
            }

            Pod {
                id: memory
                clickable: true
                onClicked: detail.show("Memory", memory)
                x: 20
                y: cpu.y + cpu.height + 14
                width: 300
                height: 212
                order: 2
                shown: window.open
                title: "Memory"
                note: `${System.size(System.memoryUsed)} of ${System.size(System.memoryTotal)}`

                Graph {
                    width: parent.width
                    height: 74
                    values: System.memoryHistory
                    tint: Theme.purple
                    describe: value => `${(value * 100).toFixed(1)}%, ${System.size(value * System.memoryTotal)}`
                }
                Column {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    spacing: 8

                    Gauge {
                        name: "In use"
                        value: `${Math.round(System.memory * 100)}%`
                        level: System.memory
                        tint: Theme.purple
                        hint: `${System.size(System.memoryUsed)} used by programs\n${System.size(System.memoryCached)} of files cached\n${System.size(System.memoryTotal - System.memoryUsed)} available`
                    }
                    Gauge {
                        visible: System.swapTotal > 0
                        name: "Swap"
                        value: System.swapUsed < 1024 ? "Unused" : System.size(System.swapUsed)
                        level: System.swapTotal ? System.swapUsed / System.swapTotal : 0
                        tint: Theme.pink
                        hint: `${System.size(System.swapUsed)} of ${System.size(System.swapTotal)}`
                    }
                }
            }

            // Middle: the planet
            Pod {
                id: space
                x: 334
                y: 68
                width: 502
                height: 438
                order: 1
                shown: window.open
                clip: true

                Orbit {
                    id: orbit
                    parent: space
                    width: parent.width
                    height: parent.height - 62
                    running: window.visible && !detail.open
                    onClicked: detail.show("Processor", space)
                }
                Rocket {
                    id: rocket
                    parent: space
                    anchors.fill: parent
                }

                Row {
                    parent: space
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 12
                    x: 12
                    width: parent.width - 24
                    height: 46

                    Repeater {
                        id: vitals

                        model: [
                            { name: "Temperature", value: System.temperature >= 0 ? `${Math.round(System.temperature)} °C` : "", hot: System.temperature > 85, hint: System.sensors.slice(0, 8).map(t => `${t.name}: ${t.value.toFixed(1)} °C`).join("
") },
                            { name: "Graphics", value: System.gpu >= 0 ? `${Math.round(System.gpu * 100)}%` : "", hot: false, hint: System.videoTotal ? `${System.size(System.videoUsed)} of ${System.size(System.videoTotal)} video memory` : "" },
                            { name: "Clock", value: System.frequency ? `${System.frequency.toFixed(1)} GHz` : "", hot: false, hint: `Average of all threads
From ${Math.min(...System.frequencies).toFixed(2)} to ${Math.max(...System.frequencies).toFixed(2)} GHz` },
                            { name: "Fan", value: System.fan >= 0 ? (System.fan > 0 ? `${Math.round(System.fan)} rpm` : "Off") : "", hot: false, hint: "" },
                            { name: "Load", value: System.load.toFixed(2), hot: System.cores.length > 0 && System.load > System.cores.length, hint: `Programs that want to run at once
${System.loads.map(l => l.toFixed(2)).join(", ")} over 1, 5 and 15 minutes
Up to ${System.cores.length} run without waiting` }
                        ].filter(v => v.value !== "")

                        Item {
                            id: vital

                            required property var modelData

                            width: parent.width / vitals.count
                            height: parent.height

                            Hint { text: vital.modelData.hint }

                            Column {
                                anchors.centerIn: parent
                                spacing: 2

                                Label {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: vital.modelData.value
                                    font.pixelSize: 16
                                    color: vital.modelData.hot ? Theme.red : Theme.text
                                }
                                Label {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: vital.modelData.name
                                    font.pixelSize: 11
                                    color: Theme.textDim
                                }
                            }
                        }
                    }
                }
            }

            // Right: controls
            Pod {
                id: controls
                x: 850
                y: 68
                width: 330
                height: 318
                order: 3
                shown: window.open
                title: "Controls"

                Column {
                    width: parent.width
                    spacing: 8

                    component Level: Row {
                        id: level

                        property alias value: slider.value
                        property alias icon: slider.icon
                        property alias fill: slider.fill

                        signal moved(value: real)

                        width: parent.width
                        spacing: 6

                        Slider {
                            id: slider
                            width: parent.width - 46
                            onMoved: value => level.moved(value)
                        }
                        Label {
                            width: 40
                            height: 28
                            horizontalAlignment: Text.AlignRight
                            text: `${Math.round(level.value * 100)}%`
                            font.pixelSize: 12
                        }
                    }

                    Level {
                        visible: Audio.available
                        value: Audio.volume
                        icon: Audio.icon
                        fill: Audio.muted ? Theme.textDim : Theme.accent
                        onMoved: value => Audio.set(value)
                    }
                    Level {
                        visible: Brightness.available
                        value: Brightness.value
                        icon: Brightness.icon
                        fill: Theme.yellow
                        onMoved: value => Brightness.set(value)
                    }
                    QuickSettings {
                        width: parent.width
                        compact: true
                    }
                }
            }

            Pod {
                id: battery
                clickable: true
                onClicked: detail.show("Battery", battery)

                readonly property UPowerDevice device: UPower.displayDevice
                readonly property bool present: device.isLaptopBattery
                readonly property bool charging: device.state === UPowerDeviceState.Charging
                readonly property int minutes: Math.round((charging ? device.timeToFull : device.timeToEmpty) / 60)

                x: 850
                y: controls.y + controls.height + 14
                width: 330
                height: 106
                order: 4
                shown: window.open
                title: present ? "Battery" : "Power"
                note: !present ? "Mains" : minutes > 0 ? `${Math.floor(minutes / 60)} h ${minutes % 60} min ${charging ? "until full" : "left"}` : UPower.onBattery ? "" : "On AC power"

                Gauge {
                    visible: battery.present
                    name: `${Math.round(battery.device.percentage * 100)}%`
                    value: `${Math.abs(battery.device.changeRate).toFixed(1)} W${battery.device.healthSupported ? `  ·  ${Math.round(battery.device.healthPercentage)}% health` : ""}`
                    level: battery.device.percentage
                    hint: `${battery.device.energy.toFixed(1)} of ${battery.device.energyCapacity.toFixed(1)} Wh${System.batteryCycles > 0 ? `\n${System.batteryCycles} charge cycles` : ""}`
                    // Full is good here.
                    tint: battery.device.percentage > 0.2 || battery.charging ? Theme.green : Theme.red
                    full: true
                }
            }

            // Below: storage, network and everything that runs
            Pod {
                id: storage
                clickable: true
                onClicked: detail.show("Storage", storage)
                x: 20
                y: 520
                width: 300
                height: 212
                order: 5
                shown: window.open
                title: "Storage and network"

                Column {
                    width: parent.width
                    spacing: 8

                    Repeater {
                        model: System.disks.filter(d => d.total > System.smallDisk).slice(0, 2)

                        Gauge {
                            required property var modelData
                            name: modelData.name
                            value: `${System.size(modelData.used)} of ${System.size(modelData.total)}`
                            level: modelData.used / modelData.total
                            tint: Theme.teal
                            hint: `${(100 * modelData.used / modelData.total).toFixed(1)}% used\n${System.size(modelData.total - modelData.used)} free`
                        }
                    }
                }
                Graph {
                    anchors.bottom: speeds.top
                    anchors.bottomMargin: 6
                    width: parent.width
                    height: System.disks.filter(d => d.total > System.smallDisk).length > 1 ? 48 : 84
                    values: System.downloadHistory
                    // At least 100 KB/s, or noise would fill the graph.
                    peak: Math.max(100000, ...System.downloadHistory)
                    describe: value => `${System.size(value / 1024)}B/s down`
                    tint: Theme.green
                }
                Row {
                    id: speeds
                    anchors.bottom: parent.bottom
                    spacing: 14

                    Label {
                        text: `↓ ${System.size(System.download / 1024)}B/s`
                        font.pixelSize: 12
                        color: Theme.green
                    }
                    Label {
                        text: `↑ ${System.size(System.upload / 1024)}B/s`
                        font.pixelSize: 12
                        color: Theme.textDim
                    }
                }
            }

            Pod {
                id: running
                x: 334
                y: 520
                width: 846
                height: 212
                order: 6
                shown: window.open

                Row {
                    id: columns

                    readonly property real share: (width - 3 * spacing) / 100

                    width: parent.width
                    height: parent.height
                    spacing: 26

                    RunningList {
                        width: 31 * columns.share
                        height: parent.height
                        title: "Processes"
                        icon: 0xf035b
                        count: "Memory   CPU"
                        none: "Measuring…"
                        entries: System.processes.slice(0, 8).map(p => ({ name: p.name, value: `${System.size(p.memory)}   ${Math.round(p.cpu)}%`, color: Theme.heat(p.cpu / 100), hint: `${p.command.slice(0, 200)}\n${p.cpu.toFixed(1)}% of one thread, ${System.size(p.memory)}\nPID ${p.pid}, ${p.user}` }))
                        onClicked: detail.show("Processes", this)
                    }
                    RunningList {
                        width: 27 * columns.share
                        height: parent.height
                        title: "Services"
                        icon: 0xf0493
                        count: System.failed.length ? `${System.failed.length} failed` : `${System.services.length} running`
                        entries: System.services.map(s => ({ name: s.name, value: s.state === "failed" ? "failed" : "", color: Entries.stateColor(s.state), hint: `${s.detail}\n${s.scope === "user" ? "Your own service" : "Service of the system"}, ${s.state}` }))
                        onClicked: detail.show("Services", this)
                    }
                    RunningList {
                        width: 24 * columns.share
                        height: parent.height
                        title: "Containers"
                        icon: 0xf0868
                        count: System.containers.length ? `${System.containers.filter(c => c.state === "running").length} of ${System.containers.length}` : ""
                        entries: System.containers.map(c => ({ name: c.name, value: c.state, color: Entries.stateColor(c.state), hint: `${c.image}\n${c.status}` }))
                        onClicked: detail.show("Containers", this)
                    }
                    RunningList {
                        width: 18 * columns.share
                        height: parent.height
                        title: "Machines"
                        icon: 0xf0379
                        count: System.machines.length ? `${System.machines.filter(m => m.state === "running").length} of ${System.machines.length}` : ""
                        entries: System.machines.map(m => ({ name: m.name, value: m.state === "running" ? `${Math.round(m.cpu)}%` : m.state, color: Entries.stateColor(m.state), hint: `${m.name} is ${m.state}\n${m.cpus} processors, ${System.size(m.memory)} memory` }))
                        onClicked: detail.show("Machines", this)
                    }
                }
            }
        }

        DetailHost {
            id: detail
            area: Qt.rect(20, 68, parent.width - 40, parent.height - 88)
            onClosed: keys.forceActiveFocus()
        }

        Rectangle {
            id: tip

            readonly property point place: parent.mapFromItem(null, Tips.position.x, Tips.position.y)

            visible: (Tips.owner?.enabled ?? false) && Tips.text !== ""
            // Below the pointer, but always inside
            x: Math.max(8, Math.min(parent.width - width - 8, place.x + 14))
            y: place.y + 22 + height > parent.height - 8 ? place.y - height - 10 : place.y + 22
            width: hint.width + 24
            height: hint.height + 16
            radius: 10
            color: "#f0232633"
            border.width: 1
            border.color: Theme.outline

            Label {
                id: hint
                x: 12
                y: 8
                width: Math.min(implicitWidth, 420)
                text: Tips.text
                wrapMode: Text.Wrap
                font.pixelSize: 12
                font.weight: Font.Medium
            }
        }
    }

    // Hangs from the lower edge.
    PipGuest {
        x: box.x + 0.2 * box.width * box.scale
        y: window.topEdge + reveal.value
        edge: "top"
        here: window.open
        topic: "mission"
        mirror: System.cpu > 0.85 ? "dizzy" : ""
    }
}
