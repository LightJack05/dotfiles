import QtQuick
import QtQuick.Shapes
import qs.components
import qs.config
import qs.services

// The CPU as a planet and its threads as satellites: the more one has to do, the
// faster it flies and the hotter it glows.
Item {
    id: root

    property bool running: false

    readonly property int count: System.cores.length
    readonly property int rings: Math.max(1, Math.ceil(count / 8))
    readonly property real centerX: width / 2
    readonly property real centerY: height / 2
    readonly property real planet: 66

    // Position of every satellite on its ring, in radians.
    property var phases: []
    // Follows the loads softly.
    property var speeds: []
    property real clock: 0
    // The satellite below the pointer waits, so that one can read it.
    property int held: -1

    signal clicked

    function ringWidth(ring: int): real {
        return planet + 50 + (width / 2 - planet - 74) * (rings === 1 ? 0.5 : ring / (rings - 1));
    }

    FrameAnimation {
        running: root.running
        onTriggered: {
            const seconds = Math.min(0.05, frameTime);
            root.clock += seconds;
            const speeds = System.cores.map((load, i) => {
                const now = root.speeds[i] ?? 0;
                return now + (load - now) * Math.min(1, seconds * 3);
            });
            root.phases = speeds.map((load, i) => {
                const ring = i % root.rings;
                const start = root.phases[i] ?? 2 * Math.PI * Math.floor(i / root.rings) / Math.ceil(root.count / root.rings) + ring * 0.5;
                if (i === root.held)
                    return start;
                // The inner ones are faster, as it should be.
                return start + seconds * (0.16 + 1.7 * load) * (1.25 - 0.25 * ring);
            });
            root.speeds = speeds;
        }
    }

    // Stars
    Repeater {
        model: 80

        Rectangle {
            required property int index

            // Scattered, but always the same.
            readonly property real a: (Math.sin(index * 127.1) * 43758.5453) % 1
            readonly property real b: (Math.sin(index * 311.7) * 24634.6345) % 1

            x: 8 + Math.abs(a) * (root.width - 16)
            y: 8 + Math.abs(b) * (root.height - 16)
            width: 1 + index % 3 * 0.6
            height: width
            radius: width / 2
            color: Theme.text
            // Every fourth one twinkles.
            opacity: index % 4 ? 0.12 + index % 5 * 0.07 : 0.15 + 0.5 * Math.abs(Math.sin(root.clock * (0.4 + index % 7 * 0.1) + index))
        }
    }

    Rectangle {
        id: shootingStar

        width: 70
        height: 1.5
        radius: 1
        rotation: 24
        opacity: 0
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: "transparent" }
            GradientStop { position: 1; color: Theme.text }
        }

        Timer {
            running: root.running
            repeat: true
            interval: 5000
            onTriggered: {
                interval = 4000 + Math.random() * 7000;
                shootingStar.x = Math.random() * root.width * 0.6;
                shootingStar.y = Math.random() * root.height * 0.35;
                flight.start();
            }
        }
        ParallelAnimation {
            id: flight
            NumberAnimation { target: shootingStar; property: "x"; from: shootingStar.x; to: shootingStar.x + 190; duration: 700; easing.type: Easing.InQuad }
            NumberAnimation { target: shootingStar; property: "y"; from: shootingStar.y; to: shootingStar.y + 85; duration: 700; easing.type: Easing.InQuad }
            SequentialAnimation {
                NumberAnimation { target: shootingStar; property: "opacity"; to: 0.8; duration: 200 }
                NumberAnimation { target: shootingStar; property: "opacity"; to: 0; duration: 500 }
            }
        }
    }

    // Rings, planet and satellites, seen at an angle.
    Item {
        anchors.fill: parent
        rotation: -14

        component Halves: Repeater {
            id: halves

            property real start

            model: root.rings

            Shape {
                id: half

                required property int index

                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    fillColor: "transparent"
                    strokeColor: Theme.outline
                    strokeWidth: 1.2
                    PathAngleArc {
                        centerX: root.centerX
                        centerY: root.centerY
                        radiusX: root.ringWidth(half.index)
                        radiusY: radiusX * 0.34
                        startAngle: halves.start
                        sweepAngle: 180
                    }
                }
            }
        }

        // Behind the planet
        Halves { start: 180 }

        Item {
            anchors.fill: parent
            z: 1

            Rectangle {
                id: glow
                anchors.centerIn: parent
                width: root.planet * 2 + 34 + 8 * Math.sin(root.clock * 1.6)
                height: width
                radius: width / 2
                color: Qt.alpha(Theme.heat(System.cpu), 0.14)
            }
            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    strokeWidth: -1
                    fillGradient: RadialGradient {
                        // Lit from the upper left
                        centerX: root.centerX - 22
                        centerY: root.centerY - 26
                        focalX: centerX
                        focalY: centerY
                        centerRadius: root.planet * 1.5
                        GradientStop { position: 0; color: Qt.lighter(Theme.heat(System.cpu), 1.35) }
                        GradientStop { position: 0.45; color: Theme.heat(System.cpu) }
                        GradientStop { position: 1; color: Qt.darker(Theme.heat(System.cpu), 3.2) }
                    }
                    PathAngleArc {
                        centerX: root.centerX
                        centerY: root.centerY
                        radiusX: root.planet
                        radiusY: root.planet
                        sweepAngle: 360
                    }
                }
            }
        }

        Item {
            anchors.fill: parent
            z: 2
            Halves { start: 0 }
        }

        Repeater {
            model: root.count

            Item {
                id: satellite

                required property int index

                readonly property real phase: root.phases[index] ?? 0
                readonly property real load: root.speeds[index] ?? 0
                readonly property real reach: root.ringWidth(index % root.rings)
                // -1 is far away, 1 is close.
                readonly property real depth: Math.sin(phase)
                readonly property real size: (7 + 8 * load) * (1 + 0.28 * depth)

                x: root.centerX + reach * Math.cos(phase)
                y: root.centerY + reach * 0.34 * depth
                z: depth < 0 ? 0.5 : 3
                opacity: 0.72 + 0.28 * depth

                Item {
                    anchors.centerIn: parent
                    width: 30
                    height: 30

                    Hint {
                        text: `Thread ${satellite.index}: ${Math.round((System.cores[satellite.index] ?? 0) * 100)}%${System.frequencies[satellite.index] ? `\n${System.frequencies[satellite.index].toFixed(2)} GHz` : ""}`
                        onHoveredChanged: {
                            if (hovered)
                                root.held = satellite.index;
                            else if (root.held === satellite.index)
                                root.held = -1;
                        }
                    }
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: satellite.size * (2 + satellite.load)
                    height: width
                    radius: width / 2
                    color: Qt.alpha(Theme.heat(satellite.load), 0.12 + 0.2 * satellite.load)
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: satellite.size
                    height: width
                    radius: width / 2
                    color: Qt.lighter(Theme.heat(satellite.load), 1.15)
                }
            }
        }
    }

    Item {
        anchors.centerIn: parent
        width: 2 * root.planet
        height: width
        z: 2.4

        Hint {
            text: `${(System.cpu * 100).toFixed(1)}% of all ${root.count} threads\nLoad ${System.loads.map(l => l.toFixed(2)).join(", ")} over 1, 5 and 15 minutes`
        }
        HoverHandler { cursorShape: Qt.PointingHandCursor }
        TapHandler { onTapped: root.clicked() }
    }

    Column {
        anchors.centerIn: parent
        z: 2.5

        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: `${Math.round(System.cpu * 100)}%`
            font.pixelSize: 32
            font.weight: Font.Bold
            color: "white"
        }
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "CPU"
            font.pixelSize: 11
            color: "white"
            opacity: 0.75
        }
    }
}
