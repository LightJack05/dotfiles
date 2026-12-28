import QtQuick
import QtQuick.Shapes
import qs.components
import qs.config

// Big eyes set low and wide, rosy cheeks and a small mouth.
Item {
    id: root

    // calm, happy, love, surprised, sleepy or dizzy
    property string mood: "calm"
    // Where it looks, from -1 to 1
    property real lookX: 0
    property real lookY: 0
    // 1 is wide open, 0 closed
    property real lids: 1
    property bool talking: false
    // A cookie in front of the mouth, 1 is whole
    property real cookie: 0

    readonly property color ink: "#1a1d2e"
    readonly property bool arched: ["happy", "love"].includes(mood)
    readonly property bool wide: mood === "surprised"

    property real gape: 0
    SequentialAnimation on gape {
        running: root.talking || root.cookie > 0
        loops: Animation.Infinite
        NumberAnimation { to: 1; duration: 90 }
        NumberAnimation { to: 0.15; duration: 90 }
    }

    // The whole face turns a little, which makes the head look round.
    Item {
        x: root.lookX * 5
        y: root.lookY * 3.5
        width: parent.width
        height: parent.height

        Repeater {
            model: [-1, 1]

            Item {
                id: eye

                required property int modelData

                x: root.width / 2 + modelData * 14 - width / 2
                y: 15
                width: 12
                height: 15

                Rectangle {
                    visible: !root.arched && root.mood !== "dizzy" && root.mood !== "sleepy"
                    anchors.centerIn: parent
                    width: root.wide ? 14 : 12
                    height: Math.max(2, (root.wide ? 18 : 15) * root.lids)
                    radius: width / 2
                    color: root.ink

                    Rectangle {
                        visible: root.lids > 0.6
                        x: 2 + root.lookX
                        y: 2.5 + root.lookY
                        width: 5
                        height: 5
                        radius: 2.5
                        color: "white"
                    }
                    Rectangle {
                        visible: root.lids > 0.6
                        x: parent.width - 5 + root.lookX
                        y: parent.height - 6 + root.lookY
                        width: 2.5
                        height: 2.5
                        radius: 1.25
                        color: "#ccffffff"
                    }
                }

                // Closed with joy, asleep, or seeing stars
                Shape {
                    visible: root.arched || root.mood === "sleepy" || root.mood === "dizzy"
                    anchors.fill: parent
                    preferredRendererType: Shape.CurveRenderer

                    ShapePath {
                        fillColor: "transparent"
                        strokeColor: root.ink
                        strokeWidth: 2.6
                        capStyle: ShapePath.RoundCap
                        joinStyle: ShapePath.RoundJoin
                        PathSvg {
                            path: root.mood === "dizzy" ? "M 2 4 L 10 12 M 10 4 L 2 12"
                                : root.mood === "sleepy" ? "M 1 8 Q 6 13 11 8"
                                : "M 1 10 Q 6 1 11 10"
                        }
                    }
                }

                Rectangle {
                    x: eye.modelData < 0 ? -7 : eye.width - 3
                    y: 15
                    width: 10
                    height: 5.5
                    radius: 2.75
                    color: Theme.pink
                    opacity: root.arched ? 0.85 : 0.5
                }
            }
        }

        // An open mouth, or a small w
        Rectangle {
            visible: root.talking || root.wide || root.cookie > 0
            anchors.horizontalCenter: parent.horizontalCenter
            y: 28
            width: root.wide && !root.talking ? 6 : 8
            height: root.wide && !root.talking ? 7 : 2 + 6 * root.gape
            radius: 3.5
            color: "#5c2342"
        }
        Shape {
            visible: !(root.talking || root.wide || root.cookie > 0)
            anchors.horizontalCenter: parent.horizontalCenter
            y: 27
            width: 12
            height: 6
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                fillColor: "transparent"
                strokeColor: root.ink
                strokeWidth: 2
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin
                PathSvg { path: root.mood === "dizzy" ? "M 1 3 Q 3.5 0 6 3 Q 8.5 6 11 3" : "M 1 1 Q 3.5 6 6 1.5 Q 8.5 6 11 1" }
            }
        }

        Icon {
            visible: root.cookie > 0
            anchors.horizontalCenter: parent.horizontalCenter
            y: 25
            code: 0xf0198
            font.pixelSize: 19
            color: "#e0a868"
            // Three bites
            scale: Math.ceil(root.cookie * 3) / 3
        }
    }
}
