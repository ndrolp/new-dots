.pragma library

// The clock popup's names, spelled once: its popup id (OpenPopup.js, the
// clock and the pomodoro bar elements) and its two tabs, the month calendar
// and the pomodoro (ClockPopupTabs.js, ClockPopup.qml). `defaultTab` is the
// one it opens on when nothing asks for a tab (IPC, the focused bar).
const calendar = "calendar";

var clockPopup = Object.freeze({
    popup: "clock",
    calendar: calendar,
    pomodoro: "pomodoro",
    defaultTab: calendar
});
