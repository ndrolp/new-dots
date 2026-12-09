import QtQuick
import "../bar" as Bar

// The Media desktop widget: the followed player's track, its title with
// cava's bars while it plays, the artist and the track's progress. Shown
// only while there is a player.
DesktopCard {
    id: mediaCard

    required property FollowedPlayer followed
    // The shell's shared cava (services/Cava.qml).
    required property var cava

    readonly property var player: followed.player
    readonly property bool playing: !!player && player.isPlaying

    widget: "media"
    width: 290
    height: 74
    active: desktop.media.enabled && player !== null

    Row {
        anchors.fill: parent
        anchors.margins: 10
        anchors.bottomMargin: 20
        spacing: 9

        ShellText {
            anchors.verticalCenter: parent.verticalCenter
            text: mediaCard.playing ? "󰏤" : "󰐊"
            color: mediaCard.theme.green
            font.pixelSize: 19

            TapHandler {
                enabled: !!mediaCard.player && mediaCard.player.canTogglePlaying
                onTapped: mediaCard.player.togglePlaying()
            }
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 38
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

            ShellText {
                width: parent.width
                text: mediaCard.player ? mediaCard.player.trackArtist : ""
                color: mediaCard.theme.textMuted
                elide: Text.ElideRight
                font.pixelSize: mediaCard.appearance.textSize - 3
            }
        }
    }

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 10
        height: 4
        radius: height / 2
        color: mediaCard.theme.backgroundSecondary
        visible: mediaCard.player && mediaCard.player.lengthSupported && mediaCard.player.length > 0

        Rectangle {
            width: parent.width * Math.min(1, Math.max(0,
                mediaCard.player && mediaCard.player.length > 0
                    ? mediaCard.followed.position / mediaCard.player.length : 0))
            height: parent.height
            radius: parent.radius
            color: mediaCard.theme.green
        }
    }
}
