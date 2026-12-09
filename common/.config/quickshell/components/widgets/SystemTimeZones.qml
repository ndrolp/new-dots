import Quickshell.Io
import QtQuick
import "WorldClock.js" as WorldClock

// The zone names the system knows, from its tz database (WorldClock.zoneNames):
// what the World clock shows and what its settings flag. `names` is null
// until the database is read, or when it can't be. Turn `reading` off to
// leave it unread.
FileView {
    property var names: null
    property bool reading: true

    path: reading ? "/usr/share/zoneinfo/tzdata.zi" : ""

    onLoaded: names = WorldClock.zoneNames(text())
}
