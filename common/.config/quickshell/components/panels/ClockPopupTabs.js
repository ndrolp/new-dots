.pragma library
.import "ClockPopupNames.js" as Names
.import "../bar/PomodoroRing.js" as PomodoroRing

// The clock popup's tabs, as its segmented choice takes them
// ({ label, value, color }): the month calendar and the pomodoro. While a
// pomodoro is started its tab carries the countdown, "Pomodoro · mm:ss", in
// the countdown's colour (PomodoroRing.countdownColor), so it shows from the
// calendar too; otherwise it reads "Pomodoro" in the usual colour.
// `colours` are the colorscheme's (Theme.qml).
function tabs(pomodoro, colours) {
    return [
        { label: "Calendar", value: Names.clockPopup.calendar },
        pomodoroTab(pomodoro, colours)
    ];
}

function pomodoroTab(pomodoro, colours) {
    if (!pomodoro || !pomodoro.started)
        return { label: "Pomodoro", value: Names.clockPopup.pomodoro };
    return {
        label: "Pomodoro · " + pomodoro.remainingLabel,
        value: Names.clockPopup.pomodoro,
        color: PomodoroRing.countdownColor(pomodoro.running, colours)
    };
}
