import QtQuick
import QtQuick.Shapes
import qs.config
import qs.services

// Pip's body, growing upwards out of the bottom edge of this item: a soft dome
// with ears that fades into the color of the frame at its foot.
Item {
    id: root

    // How far it is out, from 0 to 1
    property real rise: 0
    // Flat and wide above 0, long and thin below
    property real squash: 0
    property real hop: 0
    // Ears up at 1, hanging at -1
    property real perk: 0
    property color tint: "#86a8ff"
    property bool headphones: false

    readonly property real half: 33 * (1 + squash * 0.7)
    readonly property real depth: Math.max(0, rise * 50 * (1 - squash) + hop)
    // Top of the head
    readonly property real crown: height - depth

    default property alias face: head.data

    width: 130
    height: 96

    component Ear: Item {
        id: ear

        property int side: 1

        x: root.width / 2 + side * root.half * 0.6 - width / 2
        y: root.crown - 11
        width: 17
        height: 27
        transformOrigin: Item.Bottom
        rotation: side * (21 - 13 * root.perk)

        Rectangle {
            anchors.fill: parent
            radius: 8.5
            color: Qt.lighter(root.tint, 1.06)
        }
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 5
            width: 7
            height: 14
            radius: 3.5
            color: Theme.pink
            opacity: 0.55
        }
    }

    // Nothing shows below the edge it comes out of.
    Item {
        anchors.fill: parent
        clip: true

        Ear { side: -1 }
        Ear { side: 1 }

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeWidth: -1
                fillGradient: LinearGradient {
                    x1: 0
                    y1: root.crown
                    x2: 0
                    y2: root.height
                    GradientStop { position: 0; color: Qt.lighter(root.tint, 1.1) }
                    GradientStop { position: 0.72; color: root.tint }
                    GradientStop { position: 1; color: Theme.frame }
                }
                PathSvg {
                    path: {
                        const c = root.width / 2;
                        const b = root.height;
                        const h = root.half;
                        const d = root.depth;
                        const r = Math.min(9, d / 2);
                        return `M ${c - h - r} ${b} Q ${c - h} ${b} ${c - h} ${b - r} `
                            + `C ${c - h} ${b - d * 0.97} ${c - h * 0.66} ${b - d} ${c} ${b - d} `
                            + `C ${c + h * 0.66} ${b - d} ${c + h} ${b - d * 0.97} ${c + h} ${b - r} `
                            + `Q ${c + h} ${b} ${c + h + r} ${b} Z`;
                    }
                }
            }
        }

        Item {
            id: head
            x: root.width / 2 - width / 2
            y: root.crown
            width: 66
            height: 50
        }

        // Headphones for the music
        Shape {
            visible: root.headphones
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                fillColor: "transparent"
                strokeColor: "#262a3b"
                strokeWidth: 4
                capStyle: ShapePath.RoundCap
                PathSvg {
                    readonly property real x: root.half + 1
                    path: `M ${root.width / 2 - x} ${root.crown + 24} C ${root.width / 2 - x} ${root.crown - 9} ${root.width / 2 + x} ${root.crown - 9} ${root.width / 2 + x} ${root.crown + 24}`
                }
            }
        }
        Repeater {
            model: root.headphones ? [-1, 1] : []

            Rectangle {
                required property int modelData
                x: root.width / 2 + modelData * (root.half + 1) - width / 2
                y: root.crown + 16
                width: 10
                height: 19
                radius: 5
                color: Players.tint
                border.width: 2
                border.color: "#262a3b"
            }
        }
    }

    // Paws holding on to the edge
    Repeater {
        model: [-1, 1]

        Rectangle {
            required property int modelData
            readonly property real grip: Math.max(0, Math.min(1, root.rise * 2.2 - 0.3))

            x: root.width / 2 + modelData * 19 - width / 2
            y: root.height - 7 * grip
            width: 15
            height: 10 * grip
            radius: height / 2
            color: Qt.lighter(root.tint, 1.14)
            visible: grip > 0
        }
    }
}
