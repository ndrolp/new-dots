import QtQuick
import "NetworkGraph.js" as NetworkGraph

// The Network desktop widget's graph: the last minute of download as a soft
// filled area, and upload as a line over it, on one shared scale.
Canvas {
    id: root

    property var download: []
    property var upload: []
    property color downloadColor: "white"
    property color uploadColor: "white"

    readonly property real scalePeak: NetworkGraph.peak(download, upload)

    function strokeLine(context, line) {
        context.beginPath();
        line.forEach((point, index) => {
            if (index === 0)
                context.moveTo(point.x, point.y);
            else
                context.lineTo(point.x, point.y);
        });
        context.stroke();
    }

    onDownloadChanged: requestPaint()
    onUploadChanged: requestPaint()
    onDownloadColorChanged: requestPaint()
    onUploadColorChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        const context = getContext("2d");
        context.reset();
        context.lineWidth = 1.5;
        context.lineJoin = "round";
        // Inset by half a line so the stroke isn't clipped at the edges.
        const inset = context.lineWidth / 2;
        const graphHeight = height - 2 * inset;
        const downloadLine = NetworkGraph.points(download, NetworkGraph.historyLength, scalePeak, width, graphHeight)
            .map(point => ({ x: point.x, y: point.y + inset }));
        const uploadLine = NetworkGraph.points(upload, NetworkGraph.historyLength, scalePeak, width, graphHeight)
            .map(point => ({ x: point.x, y: point.y + inset }));

        if (downloadLine.length > 1) {
            const fill = context.createLinearGradient(0, 0, 0, height);
            fill.addColorStop(0, Qt.rgba(downloadColor.r, downloadColor.g, downloadColor.b, 0.35));
            fill.addColorStop(1, Qt.rgba(downloadColor.r, downloadColor.g, downloadColor.b, 0));
            context.beginPath();
            context.moveTo(downloadLine[0].x, height);
            downloadLine.forEach(point => context.lineTo(point.x, point.y));
            context.lineTo(downloadLine[downloadLine.length - 1].x, height);
            context.closePath();
            context.fillStyle = fill;
            context.fill();
            context.strokeStyle = downloadColor;
            strokeLine(context, downloadLine);
        }

        if (uploadLine.length > 1) {
            context.strokeStyle = uploadColor;
            strokeLine(context, uploadLine);
        }
    }
}
