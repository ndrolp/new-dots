.pragma library
.import "../StatusText.js" as StatusText
.import "../bar/CapsuleGlance.js" as CapsuleGlance

// What the Battery desktop widget shows: pure logic, no Quickshell. The
// battery is UPower's display device, read through its plain properties, so
// tests pass plain objects in its place.

// Whether there is a battery to show: without one the widget isn't there.
function shown(battery) {
    return !!battery && battery.isPresent === true;
}

// The time to full while charging ("1 h 10 m to full"), the time left
// otherwise ("3 h 20 m left"), "Calculating" while UPower doesn't know it
// yet, and nothing while it is full or a charge limit holds it.
function timeText(battery, states) {
    if (battery.state === states.FullyCharged || battery.state === states.PendingCharge)
        return "";
    if (battery.state === states.Charging)
        return battery.timeToFull > 0 ? CapsuleGlance.hoursAndMinutes(battery.timeToFull) + " to full" : "Calculating";
    return battery.timeToEmpty > 0 ? CapsuleGlance.hoursAndMinutes(battery.timeToEmpty) + " left" : "Calculating";
}

// The power profile's name, from UPower's PowerProfile (`profiles`); nothing
// without power-profiles-daemon (`profile` null) or for a profile it doesn't
// name.
function profileLabel(profile, profiles) {
    if (profile === null || profile === undefined)
        return "";
    if (profile === profiles.PowerSaver)
        return "Power saver";
    if (profile === profiles.Balanced)
        return "Balanced";
    if (profile === profiles.Performance)
        return "Performance";
    return "";
}

// What the widget says, from the battery and its UPowerDeviceState
// (`states`), and the power profile and its PowerProfile (`profiles`): its
// icon, the charge ("84%"), its state ("Charging"), the time to full or to
// empty and the power profile ("Balanced"; "" with `profile` null, without
// power-profiles-daemon).
function look(battery, states, profile, profiles) {
    return {
        icon: StatusText.batteryIcon(battery, states),
        charge: Math.round(battery.percentage * 100) + "%",
        state: StatusText.batteryStateLabel(battery, states),
        time: timeText(battery, states),
        profile: profileLabel(profile, profiles)
    };
}
