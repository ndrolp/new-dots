import Quickshell.Io
import QtQuick
import "WorldClock.js" as WorldClock

// The World clock desktop widget: a row per zone of the monitor's list with
// its label, its time in the bar clock's format and "+1" / "−1" when it is on
// another day (WorldClock.rows). Zones the system doesn't know are skipped;
// with none to show it takes no place.
DesktopCard {
    id: worldClockCard

    // The monitor's bar clock option: 12-hour time with AM/PM.
    required property bool twelveHour

    readonly property bool widgetOn: desktop.worldClock.enabled
    readonly property var zones: desktop.worldClock.zones || []
    // The zone names the system knows; none until they are read, so no zone
    // shows before it is checked.
    readonly property var knownZones: timeZones.names || []
    // The known zones of the list, whose offsets the system is asked for.
    readonly property var askedZones: zones.map(entry => String(entry.zone || "").trim())
        .filter(zone => WorldClock.zoneStatus(zone, worldClockCard.knownZones) === WorldClock.zoneKnown)
        .filter((zone, index, all) => all.indexOf(zone) === index)
    // Minutes east of UTC, by zone (WorldClock.parseOffsets).
    property var offsets: ({})
    // The current minute, in milliseconds since the epoch.
    property real now: WorldClock.minuteOf(Date.now())
    readonly property var rows: WorldClock.rows(zones, knownZones, offsets, now,
        -new Date(now).getTimezoneOffset(), twelveHour)
    readonly property int rowHeight: appearance.textSize + 10

    widget: "worldClock"
    active: widgetOn && rows.length > 0
    width: 220
    height: 20 + rows.length * rowHeight

    // Offsets change with daylight saving time: they are asked again every
    // quarter hour (WorldClock.offsetsDue), and whenever the list changes.
    function askOffsets() {
        if (!widgetOn || askedZones.length === 0)
            return;
        if (offsetQuery.running)
            offsetQuery.again = true;
        else
            offsetQuery.running = true;
    }

    onAskedZonesChanged: askOffsets()
    onWidgetOnChanged: askOffsets()
    onNowChanged: if (WorldClock.offsetsDue(now)) askOffsets()

    SystemTimeZones {
        id: timeZones

        path: worldClockCard.widgetOn ? "/usr/share/zoneinfo/tzdata.zi" : ""
    }

    Timer {
        interval: 1000
        running: worldClockCard.widgetOn
        repeat: true
        triggeredOnStart: true
        onTriggered: worldClockCard.now = WorldClock.minuteOf(Date.now())
    }

    Process {
        id: offsetQuery

        property bool again: false

        command: ["sh", "-c", "for zone; do printf '%s %s\\n' \"$zone\" \"$(TZ=\":$zone\" date +%z)\"; done",
            "sh"].concat(worldClockCard.askedZones)
        stdout: StdioCollector {
            onStreamFinished: worldClockCard.offsets = WorldClock.parseOffsets(text)
        }
        onExited: {
            if (!again)
                return;
            again = false;
            running = true;
        }
    }

    Column {
        anchors.fill: parent
        anchors.margins: 10

        Repeater {
            model: worldClockCard.rows

            delegate: Item {
                required property var modelData

                width: parent.width
                height: worldClockCard.rowHeight

                ShellText {
                    anchors.left: parent.left
                    anchors.right: time.left
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.label
                    elide: Text.ElideRight
                    color: worldClockCard.theme.textMuted
                    font.pixelSize: worldClockCard.appearance.textSize - 2
                }

                ShellText {
                    id: time

                    anchors.right: day.left
                    anchors.rightMargin: day.text !== "" ? 4 : 0
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.time
                    color: worldClockCard.theme.text
                    font.pixelSize: worldClockCard.appearance.textSize
                    font.bold: true
                }

                ShellText {
                    id: day

                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: text !== "" ? implicitWidth : 0
                    text: modelData.day
                    color: worldClockCard.theme.accent
                    font.pixelSize: worldClockCard.appearance.textSize - 3
                    font.bold: true
                }
            }
        }
    }
}
