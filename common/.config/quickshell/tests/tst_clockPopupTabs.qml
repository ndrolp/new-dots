import QtQuick
import QtTest
import "../components/panels/ClockPopupTabs.js" as ClockPopupTabs

// The clock popup's tabs: the calendar, and the pomodoro, whose label
// carries the countdown while a pomodoro is started, green while running
// and in the subtext colour while paused.
TestCase {
    name: "ClockPopupTabs"

    readonly property var colours: ({ green: "#00ff00", textMuted: "#888888" })

    function pomodoroTab(pomodoro) {
        return ClockPopupTabs.tabs(pomodoro, colours)[1];
    }

    function test_theCalendarComesFirstThenThePomodoro() {
        const tabs = ClockPopupTabs.tabs({ started: false, running: false, remainingLabel: "25:00" }, colours);

        compare(tabs.map(tab => tab.value), ["calendar", "pomodoro"]);
        compare(tabs[0].label, "Calendar");
        compare(tabs[0].color, undefined);
    }

    function test_withoutAStartedPomodoroItsTabReadsPomodoro() {
        const tab = pomodoroTab({ started: false, running: false, remainingLabel: "25:00" });

        compare(tab.label, "Pomodoro");
        compare(tab.color, undefined);
    }

    function test_aRunningPomodoroShowsItsCountdownInGreen() {
        const tab = pomodoroTab({ started: true, running: true, remainingLabel: "12:34" });

        compare(tab.label, "Pomodoro · 12:34");
        compare(tab.color, "#00ff00");
    }

    function test_aPausedPomodoroShowsItsCountdownMuted() {
        const tab = pomodoroTab({ started: true, running: false, remainingLabel: "04:05" });

        compare(tab.label, "Pomodoro · 04:05");
        compare(tab.color, "#888888");
    }

    function test_noPomodoroYetReadsPomodoro() {
        compare(pomodoroTab(null).label, "Pomodoro");
    }
}
