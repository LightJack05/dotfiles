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

    readonly property string line: {
        const count = values.length;
        if (count < 2)
            return "";
        // Few readings are stretched, so that the graph isn't empty at first.
        const step = width / (Math.max(count, 12) - 1);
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
        PathSvg { path: root.line ? `${root.line} V ${root.height} H ${root.width - (root.values.length - 1) * root.width / (Math.max(root.values.length, 12) - 1)} Z` : "" }
    }
    ShapePath {
        fillColor: "transparent"
        strokeColor: root.tint
        strokeWidth: 2
        joinStyle: ShapePath.RoundJoin
        PathSvg { path: root.line }
    }
}
