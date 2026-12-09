import Quickshell.Io
import QtQuick
import "WorldClock.js" as WorldClock

// The zone names the system knows, from its tz database (WorldClock.zoneNames):
// what the World clock shows and what its settings flag. `names` is null
// until the database is read, or when it can't be.
FileView {
    property var names: null

    path: "/usr/share/zoneinfo/tzdata.zi"

    onLoaded: names = WorldClock.zoneNames(text())
}
