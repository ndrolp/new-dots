import QtQuick
import QtTest
import "../components/widgets/WorldClock.js" as WorldClock

// What the World clock desktop widget shows: each known zone's time in the bar
// clock's format, with "+1" / "−1" when the zone is already on another day,
// and which zones the system knows.
TestCase {
    name: "WorldClock"

    // Wednesday 9 December 2026, 23:30 UTC.
    readonly property real lateUtc: Date.UTC(2026, 11, 9, 23, 30)
    // The same day, 00:30 UTC.
    readonly property real earlyUtc: Date.UTC(2026, 11, 9, 0, 30)

    // Offsets are minutes east of UTC.
    function test_aZoneAlreadyOnTomorrowOrStillOnYesterdayIsADayApart_data() {
        return [
            { tag: "Madrid at 00:30 while UTC is 23:30", now: lateUtc, local: 0, zone: 60, day: 1 },
            { tag: "Tokyo seen from Mexico City late", now: lateUtc, local: -360, zone: 540, day: 1 },
            { tag: "Mexico City seen from Madrid early", now: earlyUtc, local: 60, zone: -360, day: -1 },
            { tag: "the same day", now: lateUtc, local: 60, zone: 330, day: 0 },
            { tag: "the same zone", now: earlyUtc, local: -360, zone: -360, day: 0 }
        ];
    }

    function test_aZoneAlreadyOnTomorrowOrStillOnYesterdayIsADayApart(data) {
        compare(WorldClock.dayOffset(data.now, data.local, data.zone), data.day);
    }

    // A few lines as the system's tz database (/usr/share/zoneinfo/tzdata.zi)
    // has them: zones, links to them and rules.
    readonly property string tzdata: "# version 2026f\n"
        + "R M 1922 o - Ja 1 0 0 -\n"
        + "Z America/Mexico_City -6:36:36 - LMT 1922 Ja 1 7u\n"
        + "-7 - MST 1927 Jun 10 23\n"
        + "Z Etc/UTC 0 - UTC\n"
        + "L Etc/UTC UTC\n"
        + "L America/Mexico_City Mexico/General\n"

    function test_theSystemKnowsItsZonesAndTheirLinks() {
        compare(WorldClock.zoneNames(tzdata).sort(),
            ["America/Mexico_City", "Etc/UTC", "Mexico/General", "UTC"]);
    }

    function test_aZoneIsKnownUnknownOrNotWrittenYet_data() {
        return [
            { tag: "a zone", zone: "America/Mexico_City", status: "known" },
            { tag: "a link", zone: "UTC", status: "known" },
            { tag: "spaces around", zone: " Etc/UTC ", status: "known" },
            { tag: "a typo", zone: "America/Mexico City", status: "unknown" },
            { tag: "another case", zone: "utc", status: "unknown" },
            { tag: "a path", zone: "../../etc/passwd", status: "unknown" },
            { tag: "empty", zone: "", status: "empty" },
            { tag: "blank", zone: "  ", status: "empty" }
        ];
    }

    function test_aZoneIsKnownUnknownOrNotWrittenYet(data) {
        compare(WorldClock.zoneStatus(data.zone, WorldClock.zoneNames(tzdata)), data.status);
    }

    // Callers compare a zone's status against the module's names for them.
    function test_theStatusesAreNamed() {
        compare([WorldClock.zoneKnown, WorldClock.zoneUnknown, WorldClock.zoneEmpty],
            ["known", "unknown", "empty"]);
    }

    // The zones' offsets as the system tells them, one "<zone> <±hhmm>" line
    // each (`date +%z`).
    function test_theSystemsOffsetsAreMinutesEastOfUtc() {
        compare(WorldClock.parseOffsets("Asia/Kolkata +0530\nAmerica/St_Johns -0330\nUTC +0000\n\n"),
            { "Asia/Kolkata": 330, "America/St_Johns": -210, "UTC": 0 });
    }

    // Seen from Madrid (+60) at 00:30 UTC on 10 December: Madrid 01:30, Tokyo
    // 09:30, Mexico City still 18:30 on the 9th; Atlantis is no zone.
    readonly property real nextDay: Date.UTC(2026, 11, 10, 0, 30)
    readonly property var zones: [
        { zone: "Asia/Tokyo", label: "Office" },
        { zone: "America/Mexico_City", label: "" },
        { zone: "Atlantis/Capital", label: "Lost" },
        { zone: "", label: "Unwritten" }
    ]
    readonly property var known: ["Asia/Tokyo", "America/Mexico_City", "Europe/Madrid"]
    readonly property var offsets: ({ "Asia/Tokyo": 540, "America/Mexico_City": -360 })

    function test_eachKnownZoneIsARowWithItsLabelTimeAndDay() {
        compare(WorldClock.rows(zones, known, offsets, nextDay, 60, false), [
            { label: "Office", time: "09:30", day: "" },
            { label: "Mexico City", time: "18:30", day: "−1" }
        ]);
    }

    function test_rowsTakeTheBarClocks12HourFormat() {
        compare(WorldClock.rows(zones, known, offsets, nextDay, 60, true).map(row => row.time),
            ["9:30 AM", "6:30 PM"]);
    }

    function test_aZoneAheadIsPlusOne() {
        compare(WorldClock.rows([{ zone: "Asia/Tokyo", label: "" }], known, offsets,
            Date.UTC(2026, 11, 9, 20, 0), -360, false),
            [{ label: "Tokyo", time: "05:00", day: "+1" }]);
    }

    // A zone whose offset isn't read yet waits for it.
    function test_aZoneWithoutItsOffsetYetHasNoRow() {
        compare(WorldClock.rows(zones, known, {}, nextDay, 60, false), []);
    }

    // The widget changes once a minute: the time it shows is the minute's start.
    function test_theTimeShownIsTheMinutesStart() {
        compare(WorldClock.minuteOf(Date.UTC(2026, 11, 9, 23, 30, 59, 999)), Date.UTC(2026, 11, 9, 23, 30));
        compare(WorldClock.minuteOf(Date.UTC(2026, 11, 9, 23, 30)), Date.UTC(2026, 11, 9, 23, 30));
    }

    // The system is asked for each known zone's offset once, by its name
    // without spaces around it; unknown and unwritten zones aren't asked.
    function test_eachKnownZoneIsAskedOnce() {
        compare(WorldClock.askedZones([
            { zone: " Asia/Tokyo ", label: "Office" },
            { zone: "Atlantis/Capital", label: "" },
            { zone: "", label: "Unwritten" },
            { zone: "Asia/Tokyo", label: "Home" },
            { zone: "America/Mexico_City", label: "" }
        ], known), ["Asia/Tokyo", "America/Mexico_City"]);
    }

    function test_noZonesAskNothing() {
        compare(WorldClock.askedZones(undefined, known), []);
    }

    // Offsets change with daylight saving time, at a quarter hour of UTC in
    // every zone (half-hour and :45 zones too): they are asked again then.
    function test_offsetsAreAskedAgainEveryQuarterHour_data() {
        return [
            { tag: "on the hour", now: Date.UTC(2026, 2, 29, 1, 0), due: true },
            { tag: "a quarter past", now: Date.UTC(2026, 2, 29, 1, 15), due: true },
            { tag: "half past", now: Date.UTC(2026, 3, 5, 15, 30), due: true },
            { tag: "a quarter to", now: Date.UTC(2026, 3, 5, 15, 45), due: true },
            { tag: "another minute", now: Date.UTC(2026, 2, 29, 1, 1), due: false },
            { tag: "just before", now: Date.UTC(2026, 2, 29, 1, 14), due: false }
        ];
    }

    function test_offsetsAreAskedAgainEveryQuarterHour(data) {
        compare(WorldClock.offsetsDue(data.now), data.due);
    }

    // Before the zone names are read nothing is flagged.
    function test_withoutTheSystemsZonesYetNoZoneIsFlagged() {
        compare(WorldClock.zoneStatus("Nowhere/Atall", null), "known");
        compare(WorldClock.zoneStatus("", null), "empty");
    }
}
