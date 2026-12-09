import Quickshell
import Quickshell.Services.Mpris
import QtQuick
import QtQuick.Effects
import "../bar" as Bar
import "../../config/DesktopWidgetsModel.js" as DesktopWidgetsModel
import "../IconSource.js" as IconSource
import "CavaMedia.js" as CavaMedia

// The Cava desktop widget: just the bars, on the wallpaper: no card behind
// them, and below them the progress line and the media info when they are on.
// The bars fade out while cava is silent and back in with sound; the line and
// the info stay while the track is paused.
DesktopCard {
    id: cavaWidget

    required property FollowedPlayer followed
    // The shell's shared cava (services/Cava.qml).
    required property var cava

    readonly property var options: desktop.cava
    // While shown, it keeps the shared cava running with at least its bar
    // count; faded out in silence still counts, so cava hears the sound that
    // shows it again.
    readonly property bool drawing: active
    readonly property int barCount: options.barCount
    readonly property var player: followed.player
    // What CavaMedia.js reads of the player.
    readonly property var playerState: ({
        exists: !!player,
        playing: !!player && player.isPlaying,
        stopped: !!player && player.playbackState === MprisPlaybackState.Stopped,
        position: followed.position,
        length: player ? player.length : 0,
        lengthKnown: !!player && player.lengthSupported
    })
    readonly property bool infoShown: CavaMedia.infoShown(playerState)
    readonly property real lineProgress: CavaMedia.lineProgress(options.progress, playerState)
    readonly property string horizontal: DesktopWidgetsModel.placementOf(position).horizontal
    // The player's app icon from its desktop entry, or nothing, so the media
    // info falls back to its music note.
    readonly property string appIconSource: {
        if (!player)
            return "";
        const entry = DesktopEntries.heuristicLookup(player.desktopEntry || player.identity);
        const icon = entry ? entry.icon : "";
        if (!icon)
            return "";
        return icon.startsWith("/") || icon.indexOf("://") >= 0
            ? IconSource.forName(icon) : Quickshell.iconPath(icon, true);
    }

    widget: "cava"
    width: options.width
    height: options.height + DesktopWidgetsModel.cavaExtraHeight(options, appearance.textSize)
    color: "transparent"
    border.width: 0

    onDrawingChanged: cava.setDrawing(cavaWidget, drawing)
    Component.onCompleted: cava.setDrawing(cavaWidget, drawing)
    Component.onDestruction: cava.setDrawing(cavaWidget, false)

    Item {
        anchors.fill: parent
        layer.enabled: cavaWidget.options.shadow
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: Qt.rgba(0, 0, 0, 0.6)
            shadowBlur: 0.5
            shadowVerticalOffset: 2
            autoPaddingEnabled: true
        }

        Bar.CavaBars {
            id: cavaBars

            width: parent.width
            height: cavaWidget.options.height
            opacity: cavaWidget.cava.silent ? 0 : 1
            frame: cavaWidget.cava.heights
            barCount: cavaWidget.barCount
            gap: 2
            barWidth: Math.max(1, (width - gap * (barCount - 1)) / Math.max(1, barCount))
            colorName: cavaWidget.options.color
            progress: CavaMedia.barsProgress(cavaWidget.options.progress, cavaWidget.playerState)
            progressColorName: cavaWidget.options.progressColor
            // About three bars' worth of blend between the two colors.
            progressSoftness: 3 * (barWidth + gap)
            smoothing: cavaWidget.appearance.motion.frame

            Behavior on opacity {
                NumberAnimation {
                    duration: cavaWidget.appearance.motion.long
                    easing.type: cavaWidget.appearance.motion.easing
                }
            }
        }

        // The progress line: played in the progress color, the rest in a
        // faint bar color.
        Rectangle {
            y: cavaBars.height + DesktopWidgetsModel.cavaLineGap
            width: parent.width
            height: DesktopWidgetsModel.cavaLineHeight
            radius: height / 2
            visible: cavaWidget.options.progress === "line"
            opacity: cavaWidget.lineProgress >= 0 ? 1 : 0
            color: Qt.rgba(cavaBars.color.r, cavaBars.color.g, cavaBars.color.b, 0.3)

            Rectangle {
                width: parent.width * Math.max(0, cavaWidget.lineProgress)
                height: parent.height
                radius: parent.radius
                color: cavaBars.progressColor
            }

            Behavior on opacity {
                NumberAnimation {
                    duration: cavaWidget.appearance.motion.long
                    easing.type: cavaWidget.appearance.motion.easing
                }
            }
        }

        CavaMediaInfo {
            appearance: cavaWidget.appearance
            visible: cavaWidget.options.mediaInfo
            opacity: cavaWidget.infoShown ? 1 : 0
            x: CavaMedia.infoX(cavaWidget.horizontal, parent.width, width)
            y: parent.height - height
            maxWidth: parent.width
            title: cavaWidget.player ? (cavaWidget.player.trackTitle || cavaWidget.player.identity) : ""
            artist: cavaWidget.player ? cavaWidget.player.trackArtist : ""
            album: cavaWidget.player ? cavaWidget.player.trackAlbum : ""
            coverSource: cavaWidget.player ? cavaWidget.player.trackArtUrl : ""
            appIconSource: cavaWidget.appIconSource
            paused: cavaWidget.infoShown && !cavaWidget.playerState.playing
            noteColor: cavaBars.progressColor

            Behavior on opacity {
                NumberAnimation {
                    duration: cavaWidget.appearance.motion.long
                    easing.type: cavaWidget.appearance.motion.easing
                }
            }
        }
    }
}
