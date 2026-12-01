import QtQuick
import QtTest
import "../modules/OpenPopup.js" as OpenPopup

// At most one popup is open, on one bar: clicking its bar element again
// closes it, and clicking another opens that one instead.
TestCase {
    name: "OpenPopup"

    readonly property var leftBar: ({ name: "left" })
    readonly property var rightBar: ({ name: "right" })

    function test_noPopupIsOpenAtFirst() {
        compare(OpenPopup.none.popup, "");
        compare(OpenPopup.none.window, null);
    }

    function test_clickingAnElementOpensItsPopup() {
        const open = OpenPopup.requested(OpenPopup.none, "battery", leftBar);
        compare(open.popup, "battery");
        compare(open.window, leftBar);
    }

    function test_clickingTheSameElementAgainClosesIt() {
        const open = OpenPopup.requested(OpenPopup.none, "battery", leftBar);
        compare(OpenPopup.requested(open, "battery", leftBar), OpenPopup.none);
    }

    function test_clickingAnotherElementSwitchesToItsPopup() {
        const open = OpenPopup.requested(OpenPopup.none, "battery", leftBar);
        const next = OpenPopup.requested(open, "network", leftBar);
        compare(next.popup, "network");
        compare(next.window, leftBar);
    }

    function test_theSamePopupOnAnotherBarMovesThere() {
        const open = OpenPopup.requested(OpenPopup.none, "battery", leftBar);
        const next = OpenPopup.requested(open, "battery", rightBar);
        compare(next.popup, "battery");
        compare(next.window, rightBar);
    }

    function test_theOpenPopupClosingLeavesNoneOpen() {
        const open = OpenPopup.requested(OpenPopup.none, "battery", leftBar);
        compare(OpenPopup.closed(open, "battery", leftBar), OpenPopup.none);
    }

    // A popup that reports closing after another one took its place leaves
    // the new one open.
    function test_aPopupThatIsNoLongerOpenClosingChangesNothing() {
        const open = OpenPopup.requested(OpenPopup.none, "network", leftBar);
        compare(OpenPopup.closed(open, "battery", leftBar), open);
        compare(OpenPopup.closed(open, "network", rightBar), open);
    }

    // IPC (`notifications toggle`) opens a popup on the bar of the monitor
    // with keyboard focus.
    readonly property var bars: [
        { window: leftBar, monitor: "Philips", visible: true },
        { window: rightBar, monitor: "AOC", visible: true }
    ]

    // A popup's focus grab ends after its bar element already closed it.
    function test_aPopupDismissedAfterItsBarElementClosedItChangesNothing() {
        const closed = OpenPopup.requested(OpenPopup.requested(OpenPopup.none, "audio", leftBar), "audio", leftBar);

        compare(OpenPopup.closed(closed, "audio", leftBar), OpenPopup.none);
    }

    // Dismissed by a click elsewhere, its bar element opens it again rather
    // than toggling it shut.
    function test_clickingTheBarElementOfADismissedPopupOpensItAgain() {
        const dismissed = OpenPopup.closed(OpenPopup.requested(OpenPopup.none, "audio", leftBar), "audio", leftBar);

        compare(OpenPopup.requested(dismissed, "audio", leftBar).popup, "audio");
    }

    function test_ipcOpensThePopupOnTheFocusedMonitorsBar() {
        const open = OpenPopup.toggledOnFocusedBar(OpenPopup.none, "controlCenter", bars, "AOC");
        compare(open.popup, "controlCenter");
        compare(open.window, rightBar);
    }

    function test_ipcAgainOnTheSameBarClosesIt() {
        const open = OpenPopup.toggledOnFocusedBar(OpenPopup.none, "controlCenter", bars, "AOC");
        compare(OpenPopup.toggledOnFocusedBar(open, "controlCenter", bars, "AOC"), OpenPopup.none);
    }

    function test_ipcReplacesAnotherOpenPopup() {
        const open = OpenPopup.requested(OpenPopup.none, "battery", leftBar);
        const next = OpenPopup.toggledOnFocusedBar(open, "controlCenter", bars, "Philips");
        compare(next.popup, "controlCenter");
        compare(next.window, leftBar);
    }

    // A monitor whose bar is hidden can't hold the popup: it opens on the
    // first bar that is shown.
    function test_ipcFallsBackToAShownBarWhenTheFocusedOneIsHidden() {
        const hidden = [
            { window: leftBar, monitor: "Philips", visible: true },
            { window: rightBar, monitor: "AOC", visible: false }
        ];
        const open = OpenPopup.toggledOnFocusedBar(OpenPopup.none, "controlCenter", hidden, "AOC");
        compare(open.window, leftBar);
    }

    // Quick settings' control center button opens it, never closes it.
    function test_openingOnTheFocusedBarKeepsItOpenWhenItAlreadyIs() {
        const open = OpenPopup.openedOnFocusedBar(OpenPopup.none, "controlCenter", bars, "AOC");
        compare(open.popup, "controlCenter");
        compare(open.window, rightBar);
        compare(OpenPopup.openedOnFocusedBar(open, "controlCenter", bars, "AOC"), open);
    }

    function test_openingWithNoShownBarChangesNothing() {
        const open = OpenPopup.requested(OpenPopup.none, "battery", leftBar);
        compare(OpenPopup.openedOnFocusedBar(open, "controlCenter", [], "AOC"), open);
    }

    function test_ipcWithNoShownBarChangesNothing() {
        const open = OpenPopup.requested(OpenPopup.none, "battery", leftBar);
        compare(OpenPopup.toggledOnFocusedBar(open, "controlCenter", [], "AOC"), open);
    }
    // The wallpaper picker opens inside the focused capsule, and full-screen
    // on any other bar.
    function test_theFocusedBarIsTheCapsuleWhenItIsOne() {
        const capsules = [
            { window: leftBar, monitor: "Philips", visible: true, capsule: false },
            { window: rightBar, monitor: "AOC", visible: true, capsule: true }
        ];
        compare(OpenPopup.focusedCapsule(capsules, "AOC"), rightBar);
        compare(OpenPopup.focusedCapsule(capsules, "Philips"), null);
    }

    function test_aHiddenCapsuleIsNotTheOneIpcUses() {
        const hidden = [
            { window: leftBar, monitor: "Philips", visible: true, capsule: false },
            { window: rightBar, monitor: "AOC", visible: false, capsule: true }
        ];
        compare(OpenPopup.focusedCapsule(hidden, "AOC"), null);
    }

    function test_withNoShownBarThereIsNoCapsule() {
        compare(OpenPopup.focusedCapsule([], "AOC"), null);
    }

    // SUPER+C asks for "expanded", SUPER+N for "collapsed". Closed, the
    // shortcut opens the control center at its stage on the focused bar.
    function test_aShortcutOpensTheClosedControlCenterAtItsStage() {
        const next = OpenPopup.controlCenterShortcut(OpenPopup.none, "collapsed", "expanded",
            bars, "AOC", true);
        compare(next.open.popup, "controlCenter");
        compare(next.open.window, rightBar);
        compare(next.stage, "expanded");
    }

    function controlCenterOn(window) {
        return OpenPopup.requested(OpenPopup.none, "controlCenter", window);
    }

    // SUPER+C on the open collapsed control center expands it; SUPER+N on
    // the expanded one collapses it. It stays open.
    function test_aShortcutSwitchesTheOpenControlCenterToItsStage() {
        const open = controlCenterOn(rightBar);
        const expanded = OpenPopup.controlCenterShortcut(open, "collapsed", "expanded", bars, "AOC",
            true);
        compare(expanded.open, open);
        compare(expanded.stage, "expanded");
        const collapsed = OpenPopup.controlCenterShortcut(open, "expanded", "collapsed", bars,
            "AOC", true);
        compare(collapsed.open, open);
        compare(collapsed.stage, "collapsed");
    }

    // SUPER+C on the expanded control center closes it; SUPER+N on the
    // collapsed one closes it.
    function test_aShortcutClosesTheControlCenterAtItsOwnStage() {
        const open = controlCenterOn(rightBar);
        compare(OpenPopup.controlCenterShortcut(open, "expanded", "expanded", bars, "AOC", true).open,
            OpenPopup.none);
        compare(OpenPopup.controlCenterShortcut(open, "collapsed", "collapsed", bars, "AOC", true)
            .open, OpenPopup.none);
    }

    // Open on another monitor's bar, it moves to the focused one rather than
    // closing.
    function test_aShortcutMovesTheControlCenterOpenOnAnotherBarToTheFocusedOne() {
        const next = OpenPopup.controlCenterShortcut(controlCenterOn(leftBar), "expanded",
            "expanded", bars, "AOC", true);
        compare(next.open.window, rightBar);
        compare(next.stage, "expanded");
    }

    function test_aShortcutWithNoShownBarChangesNothing() {
        const open = controlCenterOn(leftBar);
        const next = OpenPopup.controlCenterShortcut(open, "collapsed", "expanded", [], "AOC", true);
        compare(next.open, open);
        compare(next.stage, "collapsed");
    }

    // With the control center plugin off it has no stages: either shortcut
    // opens it and, open, closes it.
    function test_withThePluginOffAShortcutJustTogglesIt() {
        const opened = OpenPopup.controlCenterShortcut(OpenPopup.none, "collapsed", "expanded",
            bars, "AOC", false);
        compare(opened.open.window, rightBar);
        compare(OpenPopup.controlCenterShortcut(opened.open, "collapsed", "expanded", bars, "AOC",
            false).open, OpenPopup.none);
    }

    // Pressing a bar element that opens no popup closes the open one.
    function test_pressingAnElementWithoutAPopupClosesTheOpenOne() {
        const open = OpenPopup.requested(OpenPopup.none, "battery", leftBar);
        compare(OpenPopup.pressedWithoutPopup(open, "workspaces"), OpenPopup.none);
        compare(OpenPopup.pressedWithoutPopup(open, "arch"), OpenPopup.none);
    }

    // The settings panel inside a capsule stays for the settings button's own
    // click, which closes it (modules/SettingsPlace.js).
    function test_pressingTheSettingsButtonLeavesTheSettingsPanelToIt() {
        const open = OpenPopup.requested(OpenPopup.none, "settings", leftBar);
        compare(OpenPopup.pressedWithoutPopup(open, "arch"), open);
        compare(OpenPopup.pressedWithoutPopup(open, "workspaces"), OpenPopup.none);
    }

    // The clock and the pomodoro both open the clock popup, each on its own
    // tab: the clock on the calendar, the pomodoro on the pomodoro.
    function test_theClockOpensTheClockPopupOnTheCalendar() {
        const open = OpenPopup.requested(OpenPopup.none, "clock", leftBar);
        compare(open.popup, "clock");
        compare(open.tab, "calendar");
        compare(open.window, leftBar);
    }

    function test_thePomodoroOpensTheClockPopupOnThePomodoro() {
        const open = OpenPopup.requested(OpenPopup.none, "pomodoro", leftBar);
        compare(open.popup, "clock");
        compare(open.tab, "pomodoro");
    }

    function test_clickingTheOtherOwnerSwitchesTabAndKeepsItOpen() {
        const calendar = OpenPopup.requested(OpenPopup.none, "clock", leftBar);
        const pomodoro = OpenPopup.requested(calendar, "pomodoro", leftBar);
        compare(pomodoro.popup, "clock");
        compare(pomodoro.tab, "pomodoro");
        compare(pomodoro.window, leftBar);
        compare(OpenPopup.requested(pomodoro, "clock", leftBar).tab, "calendar");
    }

    function test_clickingTheOwnerOfTheShownTabClosesIt() {
        const calendar = OpenPopup.requested(OpenPopup.none, "clock", leftBar);
        compare(OpenPopup.requested(calendar, "clock", leftBar), OpenPopup.none);
        const pomodoro = OpenPopup.requested(OpenPopup.none, "pomodoro", leftBar);
        compare(OpenPopup.requested(pomodoro, "pomodoro", leftBar), OpenPopup.none);
    }

    // The tab chosen in the popup is the shown one: its owner then closes it.
    function test_aTabChosenInThePopupIsTheOneItsOwnerCloses() {
        const calendar = OpenPopup.requested(OpenPopup.none, "clock", leftBar);
        const chosen = OpenPopup.tabChosen(calendar, "clock", leftBar, "pomodoro");
        compare(chosen.popup, "clock");
        compare(chosen.tab, "pomodoro");
        compare(OpenPopup.requested(chosen, "pomodoro", leftBar), OpenPopup.none);
        compare(OpenPopup.requested(chosen, "clock", leftBar).tab, "calendar");
    }

    // A tab chosen in a popup that is no longer open changes nothing.
    function test_aTabChosenInAPopupNoLongerOpenChangesNothing() {
        const open = OpenPopup.requested(OpenPopup.none, "battery", leftBar);
        compare(OpenPopup.tabChosen(open, "clock", leftBar, "pomodoro"), open);
    }

    function test_theClockPopupOnAnotherBarOpensThereOnTheClickedTab() {
        const open = OpenPopup.requested(OpenPopup.none, "clock", leftBar);
        const next = OpenPopup.requested(open, "clock", rightBar);
        compare(next.window, rightBar);
        compare(next.tab, "calendar");
    }

    // Opened without a clicked element (IPC, the focused bar), the clock
    // popup shows the calendar, so the clock then closes it.
    function test_theClockPopupOpenedOnTheFocusedBarShowsTheCalendar() {
        const open = OpenPopup.openedOnFocusedBar(OpenPopup.none, "clock", bars, "AOC");
        compare(open.popup, "clock");
        compare(open.tab, "calendar");
        compare(OpenPopup.requested(open, "clock", rightBar), OpenPopup.none);
    }

    function test_aPopupWithoutTabsHasNoTab() {
        compare(OpenPopup.requested(OpenPopup.none, "battery", leftBar).tab, "");
    }
}
