import QtQuick
import "../BarPosition.js" as BarPosition
import "../../config" as Config
import "../../services/CavaOutput.js" as CavaOutput

// What the Cava bar element draws: `barCount` bars 1px apart, resampled from
// the frame the shared cava prints. On a top or bottom bar they rise from the
// bottom; on a side bar they run down it and grow from the screen's edge. Flat
// heights leave a thin line, so the element never looks empty.
Item {
    id: root

    // The latest frame of the shared cava, one height from 0 to 1 per bar;
    // it may hold more bars than this draws.
    property var frame: []
    property int barCount: 12
    property real barWidth: 3
    // The Bar position.
    property string barPosition: "top"
    // One of the theme's named colors, so it follows the theme, or "white".
    property string colorName: "blue"
    // How long a bar takes to reach its next height (appearance.motion.frame).
    property int smoothing: 0
    // The played fraction of the track, from 0 to 1: on a top or bottom bar,
    // the bars are painted in `progressColorName` from the left up to that
    // point, splitting the bar it falls in. Below 0, nothing is painted.
    property real progress: -1
    property string progressColorName: "accent"
    readonly property color progressColor: progressColorName === "white" ? "#ffffff"
        : theme[progressColorName] || theme.accent
    readonly property real progressX: progress < 0 || sideBar ? -1 : width * Math.min(1, progress)
    // How wide, in pixels, the blend from the progress color to the bar color
    // is. At 0 the edge splits the bar it falls in; above it, each bar takes
    // a mix of both colors, the edge glides between the player's position
    // ticks and the progress fades in and out instead of snapping.
    property real progressSoftness: 0
    readonly property bool soft: progressSoftness > 0
    // Where the soft edge is drawn; it stays put while the progress is hidden,
    // so it fades out where it was.
    property real edgeX: 0
    // How much of the progress color the soft edge shows, from 0 to 1.
    property real progressStrength: progressX >= 0 ? 1 : 0
    readonly property var heights: CavaOutput.resample(frame, barCount)
    readonly property color color: colorName === "white" ? "#ffffff" : theme[colorName] || theme.blue
    property real gap: 1
    readonly property real flatHeight: 2

    readonly property bool sideBar: BarPosition.sideBar(barPosition)
    readonly property int length: barCount > 0 ? barCount * (barWidth + gap) - gap : 0

    implicitWidth: sideBar ? 0 : length
    implicitHeight: sideBar ? length : 0

    Config.Theme {
        id: theme
    }

    onProgressXChanged: {
        if (progressX >= 0)
            edgeX = progressX;
    }
    Component.onCompleted: {
        if (progressX >= 0)
            edgeX = progressX;
    }

    // Glides across one tick of the player's position (once a second).
    Behavior on edgeX {
        enabled: root.soft

        NumberAnimation {
            duration: 1000
        }
    }

    Behavior on progressStrength {
        enabled: root.soft

        NumberAnimation {
            duration: 400
            easing.type: Easing.InOutQuad
        }
    }

    // The bar color with `amount` (0 to 1) of the progress color mixed in.
    function mixed(amount) {
        const a = color, b = progressColor;
        return Qt.rgba(a.r + (b.r - a.r) * amount, a.g + (b.g - a.g) * amount,
            a.b + (b.b - a.b) * amount, a.a + (b.a - a.a) * amount);
    }

    Repeater {
        model: root.barCount

        delegate: Rectangle {
            required property int index

            readonly property real start: index * (root.barWidth + root.gap)
            readonly property real level: root.heights[index] || 0

            x: !root.sideBar ? start : root.barPosition === "right" ? root.width - width : 0
            y: root.sideBar ? start : root.height - height
            width: root.sideBar ? Math.max(root.flatHeight, root.width * level) : root.barWidth
            height: root.sideBar ? root.barWidth : Math.max(root.flatHeight, root.height * level)
            radius: 1
            // With a soft edge, how much of the progress color this bar takes:
            // all of it well behind the edge, none well ahead.
            readonly property real played: !root.soft ? 0
                : root.progressStrength * Math.max(0, Math.min(1,
                    (root.edgeX - (start + root.barWidth / 2)) / root.progressSoftness + 0.5))
            color: root.soft ? root.mixed(played) : root.color

            // The played part of this bar, in the progress color.
            Rectangle {
                objectName: "barProgress"
                width: Math.max(0, Math.min(parent.width, root.progressX - parent.x))
                height: parent.height
                visible: !root.soft && width > 0
                radius: parent.radius
                color: root.progressColor
            }

            Behavior on width {
                enabled: root.sideBar

                NumberAnimation {
                    duration: root.smoothing
                }
            }

            Behavior on height {
                enabled: !root.sideBar

                NumberAnimation {
                    duration: root.smoothing
                }
            }
        }
    }
}
