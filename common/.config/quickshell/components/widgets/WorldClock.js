.pragma library
.import "../bar/ClockText.js" as ClockText

// The World clock desktop widget's logic (WorldClockDesktopWidget.qml): pure,
// no Quickshell. Offsets are minutes east of UTC; times are milliseconds since
// the epoch.

const minuteMs = 60 * 1000;
const dayMs = 24 * 60 * minuteMs;

// The start of the minute `time` falls in.
function minuteOf(time) {
    return Math.floor(time / minuteMs) * minuteMs;
}

// Whether the zones' offsets are asked again at the minute `now`: every
// quarter hour of UTC, when daylight saving time changes them in any zone
// (half-hour and :45 offsets included).
function offsetsDue(now) {
    return Math.floor(now / minuteMs) % 15 === 0;
}

// The day number of the wall clock at `offset` minutes from UTC at `now`.
function dayNumber(now, offset) {
    return Math.floor((now + offset * minuteMs) / dayMs);
}

// How many days the zone at `zoneOffset` is ahead of the local zone at
// `localOffset` at `now`: 1 when it is already tomorrow there, -1 when it is
// still yesterday, 0 on the same day.
function dayOffset(now, localOffset, zoneOffset) {
    return dayNumber(now, zoneOffset) - dayNumber(now, localOffset);
}

// The zone names the system knows, from its tz database as text
// (/usr/share/zoneinfo/tzdata.zi): its zones ("Z <name> …") and the links to
// them ("L <target> <name>").
function zoneNames(tzdata) {
    const names = [];
    String(tzdata || "").split("\n").forEach(line => {
        const fields = line.trim().split(/\s+/);
        if (fields[0] === "Z" && fields.length > 1)
            names.push(fields[1]);
        else if (fields[0] === "L" && fields.length > 2)
            names.push(fields[2]);
    });
    return names;
}

// What zoneStatus answers; callers compare against these.
const zoneKnown = "known";
const zoneUnknown = "unknown";
const zoneEmpty = "empty";

// Whether `zone` is one of `known` (zoneNames): zoneKnown, zoneUnknown, or
// zoneEmpty while nothing is written. Until the system's zones are read
// (`known` null) no zone is flagged.
function zoneStatus(zone, known) {
    const name = String(zone || "").trim();
    if (name === "")
        return zoneEmpty;
    if (!known)
        return zoneKnown;
    return known.indexOf(name) !== -1 ? zoneKnown : zoneUnknown;
}

// The zones of `zones` ({ zone, label }) whose offsets the system is asked
// for: each one it knows (`known`, zoneNames) once, by its trimmed name.
function askedZones(zones, known) {
    return (zones || []).map(entry => String(entry.zone || "").trim())
        .filter(zone => zoneStatus(zone, known) === zoneKnown)
        .filter((zone, index, all) => all.indexOf(zone) === index);
}

// The zones' offsets, by name, from the system's "<zone> <±hhmm>" lines (one
// per zone, its `date +%z`).
function parseOffsets(text) {
    const offsets = {};
    String(text || "").split("\n").forEach(line => {
        const match = line.trim().match(/^(\S+)\s+([+-])(\d\d)(\d\d)$/);
        if (match)
            offsets[match[1]] = (match[2] === "-" ? -1 : 1) * (Number(match[3]) * 60 + Number(match[4]));
    });
    return offsets;
}

// What a zone is called without a label of its own: its city, "Mexico City"
// for "America/Mexico_City".
function zoneLabel(zone) {
    const parts = zone.split("/");
    return parts[parts.length - 1].replace(/_/g, " ");
}

// What the widget shows at `now`: a row { label, time, day } per zone of
// `zones` ({ zone, label }) that the system knows (`known`, zoneNames) and
// whose offset is read (`offsets`, parseOffsets); the rest are skipped. The
// time is the bar clock's (12-hour with `twelveHour`); the day is "+1" or
// "−1" when the zone is on another day than here (`localOffset`), else "".
function rows(zones, known, offsets, now, localOffset, twelveHour) {
    return (zones || []).filter(entry => zoneStatus(entry.zone, known) === zoneKnown
        && offsets[entry.zone.trim()] !== undefined).map(entry => {
        const zone = entry.zone.trim();
        const offset = offsets[zone];
        const wall = new Date(now + offset * minuteMs);
        const clock = { getHours: () => wall.getUTCHours(), getMinutes: () => wall.getUTCMinutes() };
        const day = dayOffset(now, localOffset, offset);
        return {
            label: String(entry.label || "").trim() || zoneLabel(zone),
            time: ClockText.timeText(clock, twelveHour),
            day: day > 0 ? "+" + day : day < 0 ? "−" + (-day) : ""
        };
    });
}
