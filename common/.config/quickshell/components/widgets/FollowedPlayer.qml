import Quickshell
import Quickshell.Services.Mpris
import QtQuick

// The player the desktop widgets follow (the one playing, otherwise the
// first) and how far its track has played, counted each second between the
// player's own reports.
Scope {
    id: followed

    readonly property var player: Mpris.players.values.find(candidate => candidate.isPlaying)
        || (Mpris.players.values.length > 0 ? Mpris.players.values[0] : null)
    property real position: 0
    property string trackKey: ""

    function updatePosition() {
        const key = player ? player.identity + "\u0000" + player.trackTitle + "\u0000" + player.length : "";

        if (key !== trackKey) {
            trackKey = key;
            position = player ? player.position : 0;
        } else if (player) {
            position = player.isPlaying ? Math.min(player.length, position + 1) : player.position;
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: followed.updatePosition()
    }
}
