.pragma library

// The clock popup's tabs, as its segmented choice takes them
// ({ label, value, color }): the month calendar and the pomodoro. While a
// pomodoro is started its tab carries the countdown, "Pomodoro · mm:ss",
// green while running and in the subtext colour while paused, so it shows
// from the calendar too; otherwise it reads "Pomodoro" in the usual colour.
// `colours` are the colorscheme's (Theme.qml).
function tabs(pomodoro, colours) {
    return [
        { label: "Calendar", value: "calendar" },
        pomodoroTab(pomodoro, colours)
    ];
}

function pomodoroTab(pomodoro, colours) {
    if (!pomodoro || !pomodoro.started)
        return { label: "Pomodoro", value: "pomodoro" };
    return {
        label: "Pomodoro · " + pomodoro.remainingLabel,
        value: "pomodoro",
        color: pomodoro.running ? colours.green : colours.textMuted
    };
}
