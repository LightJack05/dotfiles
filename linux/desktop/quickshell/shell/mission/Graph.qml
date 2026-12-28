import QtQuick
import QtQuick.Shapes
import qs.config

// The last minute of a reading as a filled curve.
Shape {
    id: root

    property var values: []
    // Value at the upper end
    property real peak: 1
    property color tint: Theme.accent
    // Turns a value into text for the hint.
    property var describe: value => `${Math.round(value * 100)}%`

    // Few readings are stretched, so that the graph isn't empty at first.
    readonly property real step: width / (Math.max(values.length, 12) - 1)
    // The reading below the pointer
    readonly property int pointed: {
        if (!hint.hovered || values.length < 2)
            return -1;
        const back = Math.round((width - hint.point.position.x) / step);
        return Math.max(0, Math.min(values.length - 1, values.length - 1 - back));
    }

    Hint {
        id: hint
        text: {
            if (root.pointed < 0)
                return "";
            const ago = root.values.length - 1 - root.pointed;
            return `${root.describe(root.values[root.pointed])}\n${ago === 0 ? "Now" : `${ago} s ago`}`;
        }
    }
    Rectangle {
        visible: root.pointed >= 0
        x: root.width - (root.values.length - 1 - root.pointed) * root.step - width / 2
        y: root.height - 2 - (root.height - 4) * Math.min(1, (root.values[root.pointed] ?? 0) / Math.max(0.0001, root.peak)) - height / 2
        z: 1
        width: 9
        height: 9
        radius: 4.5
        color: root.tint
        border.width: 2
        border.color: Theme.text
    }

    readonly property string line: {
        const count = values.length;
        if (count < 2)
            return "";
        // New ones come in from the right.
        const x = i => (width - (count - 1 - i) * step).toFixed(1);
        const y = i => (height - 2 - (height - 4) * Math.min(1, values[i] / Math.max(0.0001, peak))).toFixed(1);
        let path = `M ${x(0)} ${y(0)} `;
        for (let i = 1; i < count; i++) {
            const middle = ((Number(x(i - 1)) + Number(x(i))) / 2).toFixed(1);
            path += `C ${middle} ${y(i - 1)} ${middle} ${y(i)} ${x(i)} ${y(i)} `;
        }
        return path;
    }

    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        strokeWidth: -1
        fillGradient: LinearGradient {
            y2: root.height
            GradientStop { position: 0; color: Qt.alpha(root.tint, 0.4) }
            GradientStop { position: 1; color: Qt.alpha(root.tint, 0) }
        }
        PathSvg { path: root.line ? `${root.line} V ${root.height} H ${root.width - (root.values.length - 1) * root.step} Z` : "" }
    }
    ShapePath {
        fillColor: "transparent"
        strokeColor: root.tint
        strokeWidth: 2
        joinStyle: ShapePath.RoundJoin
        PathSvg { path: root.line }
    }
}
