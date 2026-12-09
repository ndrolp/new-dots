import QtQuick
import ".." as Components
import "../bar" as Bar
import "../panels/MediaCard.js" as MediaCard
import "../StatusText.js" as StatusText
import "MediaDesktop.js" as MediaDesktop

// The Media desktop widget: the followed player's track, its title with
// cava's bars while it plays, the artist and the track's progress. Shown
// only while there is a player. The one desktop widget with controls:
// previous, play/pause and next, a progress line dragged to seek, and a
// scroll over it skips one track per gesture, as over the bar's media.
DesktopCard {
    id: mediaCard

    required property FollowedPlayer followed
    // The shell's shared cava (services/Cava.qml).
    required property var cava

    readonly property var player: followed.player
    readonly property bool playing: !!player && player.isPlaying
    readonly property bool seekable: !!player && player.canSeek && player.length > 0
    // While the progress line is dragged, the fraction under the pointer; -1
    // otherwise. The line and the time follow it; playback moves on release.
    property real dragFraction: -1
    readonly property real shownPosition: dragFraction >= 0 && player
        ? dragFraction * player.length : followed.position

    // Moves playback to `target` seconds. A player that can't take a position
    // may still seek by an offset (Mpris docs).
    function seekTo(target) {
        if (!seekable)
            return;

        const clamped = Math.max(0, Math.min(player.length, target));
        if (player.positionSupported)
            player.position = clamped;
        else
            player.seek(clamped - followed.position);
        followed.position = clamped;
    }

    widget: "media"
    interactive: true
    width: 290
    height: 74
    active: desktop.media.enabled && player !== null

    // A control's glyph: brighter while hovered, faded while the player
    // can't do it.
    component MediaButton: ShellText {
        id: button

        // Whether the player can do it now.
        property bool available: true
        required property color restColor
        required property color hoverColor

        signal activated

        anchors.verticalCenter: parent.verticalCenter
        color: buttonArea.containsMouse ? hoverColor : restColor
        opacity: available ? 1 : 0.35
        font.pixelSize: 17

        MouseArea {
            id: buttonArea

            anchors.fill: parent
            anchors.margins: -3
            enabled: button.available
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: button.activated()
        }
    }

    // Scrolling skips the followed player to the next or previous track, at
    // most one per notch or touchpad gesture.
    Components.WheelStepHandler {
        onStepped: step => MediaCard.skipTrack(mediaCard.player, step)
    }

    Row {
        anchors.fill: parent
        anchors.margins: 10
        anchors.bottomMargin: 20
        spacing: 9

        Row {
            id: controls

            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            MediaButton {
                text: "󰒮"
                restColor: mediaCard.theme.textMuted
                hoverColor: mediaCard.theme.text
                available: !!mediaCard.player && mediaCard.player.canGoPrevious
                onActivated: mediaCard.player.previous()
            }

            MediaButton {
                text: mediaCard.playing ? "󰏤" : "󰐊"
                restColor: mediaCard.theme.green
                hoverColor: Qt.lighter(mediaCard.theme.green, 1.3)
                font.pixelSize: 19
                available: !!mediaCard.player && mediaCard.player.canTogglePlaying
                onActivated: mediaCard.player.togglePlaying()
            }

            MediaButton {
                text: "󰒭"
                restColor: mediaCard.theme.textMuted
                hoverColor: mediaCard.theme.text
                available: !!mediaCard.player && mediaCard.player.canGoNext
                onActivated: mediaCard.player.next()
            }
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - controls.width - parent.spacing
            spacing: 2

            // The title, with cava's bars filling the rest of the row while
            // the track plays. A long title leaves room for at least
            // `minimumBars` of them.
            Row {
                id: mediaTitleRow

                readonly property int minimumBars: 6
                readonly property real barStep: mediaBars.barWidth + mediaBars.gap

                width: parent.width
                spacing: 8

                ShellText {
                    id: mediaTitle

                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(implicitWidth, parent.width - (mediaBars.visible
                        ? mediaTitleRow.minimumBars * mediaTitleRow.barStep - mediaBars.gap
                            + parent.spacing
                        : 0))
                    text: mediaCard.player ? mediaCard.player.trackTitle : ""
                    color: mediaCard.theme.text
                    elide: Text.ElideRight
                    font.pixelSize: mediaCard.appearance.textSize
                    font.bold: true
                }

                Bar.MediaLiveBars {
                    id: mediaBars

                    anchors.verticalCenter: parent.verticalCenter
                    visible: mediaCard.playing
                    height: Math.round(mediaTitle.font.pixelSize * 0.9)
                    width: implicitWidth
                    // As many as fit in what the title leaves.
                    barCount: Math.max(mediaTitleRow.minimumBars, Math.floor(
                        (mediaTitleRow.width - mediaTitle.width - mediaTitleRow.spacing + gap)
                            / mediaTitleRow.barStep))
                    barWidth: 2
                    cava: mediaCard.cava
                    motion: mediaCard.appearance.motion
                    playing: mediaCard.playing
                    drawing: mediaCard.active && mediaCard.playing
                    smoothing: bars.source === "cava" ? mediaCard.appearance.motion.frame
                        : Math.min(mediaCard.appearance.motion.frame * 3, equaliserInterval)
                }
            }

            // The artist, and the elapsed and total time while the progress
            // line is hovered or dragged.
            Item {
                width: parent.width
                height: artist.implicitHeight

                ShellText {
                    id: artist

                    width: parent.width - (trackTime.visible ? trackTime.width + 8 : 0)
                    text: mediaCard.player ? mediaCard.player.trackArtist : ""
                    color: mediaCard.theme.textMuted
                    elide: Text.ElideRight
                    font.pixelSize: mediaCard.appearance.textSize - 3
                }

                ShellText {
                    id: trackTime

                    anchors.right: parent.right
                    visible: progressLine.visible && progressLine.engaged
                    text: StatusText.duration(mediaCard.shownPosition) + " / "
                        + StatusText.duration(mediaCard.player ? mediaCard.player.length : 0)
                    color: mediaCard.theme.text
                    font.pixelSize: mediaCard.appearance.textSize - 3
                }
            }
        }
    }

    // The track's progress: a thin line with a taller area to grab, dragged
    // to seek. Hovered or dragged, it thickens and the time shows. Without a
    // known length there is none.
    Item {
        id: progressLine

        readonly property bool engaged: seekArea.containsMouse || mediaCard.dragFraction >= 0

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        anchors.bottomMargin: 5
        height: 14
        visible: !!mediaCard.player && mediaCard.player.lengthSupported && mediaCard.player.length > 0

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            height: progressLine.engaged && mediaCard.seekable ? 6 : 4
            radius: height / 2
            color: mediaCard.theme.backgroundSecondary

            Behavior on height {
                NumberAnimation { duration: mediaCard.appearance.motion.short }
            }

            Rectangle {
                width: parent.width * Math.min(1, Math.max(0,
                    mediaCard.player && mediaCard.player.length > 0
                        ? mediaCard.shownPosition / mediaCard.player.length : 0))
                height: parent.height
                radius: parent.radius
                color: mediaCard.theme.green
            }
        }

        MouseArea {
            id: seekArea

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: mediaCard.seekable ? Qt.PointingHandCursor : Qt.ArrowCursor
            preventStealing: true

            onPressed: mouse => {
                if (mediaCard.seekable)
                    mediaCard.dragFraction = MediaDesktop.seekFraction(mouse.x, width);
            }
            onPositionChanged: mouse => {
                if (pressed && mediaCard.dragFraction >= 0)
                    mediaCard.dragFraction = MediaDesktop.seekFraction(mouse.x, width);
            }
            onReleased: mouse => {
                if (mediaCard.dragFraction < 0)
                    return;
                const fraction = MediaDesktop.seekFraction(mouse.x, width);
                mediaCard.dragFraction = -1;
                mediaCard.seekTo(fraction * mediaCard.player.length);
            }
            onCanceled: mediaCard.dragFraction = -1
        }
    }
}
