import QtQuick
import "NetworkGraph.js" as NetworkGraph

// One of the System desktop widget's graphs: the last minute of a metric as a
// soft filled area under a line, in `color`, on a fixed scale from `low` to
// `high`.
Canvas {
    id: root

    property var history: []
    property color color: "white"
    property real low: 0
    property real high: 100

    onHistoryChanged: requestPaint()
    onColorChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        const context = getContext("2d");
        context.reset();
        context.lineWidth = 1.5;
        context.lineJoin = "round";
        const inset = context.lineWidth / 2;
        const shifted = (history || []).map(value => Math.max(0, value - low));
        const line = NetworkGraph.points(shifted, NetworkGraph.historyLength,
            Math.max(1, high - low), width, height - 2 * inset)
            .map(point => ({ x: point.x, y: point.y + inset }));

        if (line.length < 2)
            return;

        const fill = context.createLinearGradient(0, 0, 0, height);
        fill.addColorStop(0, Qt.rgba(color.r, color.g, color.b, 0.45));
        fill.addColorStop(1, Qt.rgba(color.r, color.g, color.b, 0.02));
        context.beginPath();
        context.moveTo(line[0].x, height);
        line.forEach(point => context.lineTo(point.x, point.y));
        context.lineTo(line[line.length - 1].x, height);
        context.closePath();
        context.fillStyle = fill;
        context.fill();

        context.beginPath();
        line.forEach((point, index) => {
            if (index === 0)
                context.moveTo(point.x, point.y);
            else
                context.lineTo(point.x, point.y);
        });
        context.strokeStyle = color;
        context.stroke();
    }
}
