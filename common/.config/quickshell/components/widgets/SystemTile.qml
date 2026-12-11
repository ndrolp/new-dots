import QtQuick
import "SystemDesktop.js" as SystemDesktop

// One metric of the System desktop widget: its icon and label in its colour,
// its value large, a detail under it, and its last minute as a graph along the
// bottom. Its colour is its own while the metric is fine, yellow while busy
// and red while high (SystemDesktop.levelColor).
Rectangle {
    id: tile

    // The System desktop widget it's in: its appearance, theme and tile width.
    required property var card

    required property string icon
    required property string label
    required property string value
    property string detail: ""
    // How busy it is, from 0 to 1, for its colour.
    required property real fraction
    required property color baseColor
    property var history: []
    // The graph's scale.
    property real low: 0
    property real high: 100
    property color tint: SystemDesktop.levelColor(fraction, baseColor, tile.card.theme)

    width: card.tileWidth
    height: 66
    radius: Math.max(4, tile.card.appearance.radius - 4)
    color: Qt.rgba(tint.r, tint.g, tint.b, 0.12)
    border.color: Qt.rgba(tint.r, tint.g, tint.b, 0.35)
    border.width: 1
    clip: true

    Behavior on tint {
        ColorAnimation {
            duration: tile.card.appearance.motion.long
        }
    }

    SystemGraph {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 1
        height: parent.height * 0.5
        radius: Math.max(0, tile.radius - 1)
        history: tile.history
        color: tile.tint
        low: tile.low
        high: tile.high
    }

    ShellText {
        x: 8
        y: 6
        text: tile.icon + "  " + tile.label
        color: tile.tint
        font.pixelSize: tile.card.appearance.textSize - 4
        font.bold: true
    }

    ShellText {
        anchors.right: parent.right
        anchors.rightMargin: 8
        y: 4
        text: tile.value
        color: tile.card.theme.text
        font.pixelSize: tile.card.appearance.textSize + 2
        font.bold: true
    }

    ShellText {
        x: 8
        y: 24
        width: parent.width - 16
        text: tile.detail
        visible: text !== ""
        color: tile.card.theme.textMuted
        elide: Text.ElideRight
        font.pixelSize: tile.card.appearance.textSize - 5
    }
}
