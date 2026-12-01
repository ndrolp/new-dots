import QtQuick
import "." as Panels
import "../bar" as Bar
import "../../config" as Config
import "ClockPopupNames.js" as Names
import "ClockPopupSwitch.js" as ClockPopupSwitch
import "ClockPopupTabs.js" as ClockPopupTabs
import "MonthCalendar.js" as MonthCalendar

// The clock popup, which both the clock and the pomodoro open: a segmented
// choice of two tabs, the month calendar and the pomodoro. Which tab it
// shows is kept with which popup is open (OpenPopup.js), so it opens on the
// clicked element's tab and the element of the shown tab closes it. It takes
// the shown tab's height. Switching tabs while open crossfades, as a
// capsule's contents do (ClockPopupSwitch.js): the old tab fades and shrinks
// to 0.95 while the popup resizes to the new one (on the capsule's spring
// inside a capsule, which follows it), and the new one fades and grows in a
// third of the way through; the tabs are cut to the popup as it resizes.
// Opening on a tab, or under Reduce motion, it switches at once.
BarPopup {
    id: root

    required property var pomodoro

    // The tab shown: the calendar or the pomodoro (ClockPopupNames.js).
    readonly property string tab: popups.activeTab === Names.clockPopup.pomodoro
        ? Names.clockPopup.pomodoro : Names.clockPopup.calendar
    // The month the calendar shows, { year, month }: the current one each
    // time it opens; switching tabs keeps it.
    property var shownMonth: MonthCalendar.current(new Date())
    // Today, for the calendar's highlight: kept current while open.
    property date today: new Date()
    // The tabs, as the segmented choice takes them: the pomodoro's carries
    // its countdown while one is started (ClockPopupTabs.js).
    readonly property var tabs: ClockPopupTabs.tabs(pomodoro, theme)
    // The tab shown now: the new one from when the crossfade to it starts.
    readonly property string shownTab: crossfade.shownKey === Names.clockPopup.pomodoro
        ? Names.clockPopup.pomodoro : Names.clockPopup.calendar
    readonly property real shownTabHeight: shownTab === Names.clockPopup.pomodoro
        ? pomodoroTab.implicitHeight : calendar.implicitHeight
    // Switching tabs while shown animates; opening doesn't (the reveal covers
    // it), nor does anything under Reduce motion (its timings are 0).
    readonly property bool switchAnimates: open && reveal === 1

    popup: Names.clockPopup.popup
    popupWidth: 320

    onOpenChanged: {
        if (open) {
            today = new Date();
            shownMonth = MonthCalendar.current(today);
        }
    }

    // Resizes to the shown tab: at once unless it animates. The window takes
    // the larger of both tabs for the whole animation; the surface grows or
    // shrinks inside it, and a capsule round it follows.
    onShownTabHeightChanged: {
        resizing.stop();
        const spring = ClockPopupSwitch.resize(appearance.motion, inside, tabClip.height, shownTabHeight);
        if (!switchAnimates || spring.duration <= 0) {
            tabClip.height = shownTabHeight;
            heldHeight = 0;
            return;
        }
        heldHeight = Math.max(heldHeight, content.height,
            tabChoice.height + content.spacing + shownTabHeight);
        resizing.duration = spring.duration;
        resizing.easing.type = spring.easing;
        resizing.easing.overshoot = spring.overshoot;
        resizing.to = shownTabHeight;
        resizing.start();
    }

    NumberAnimation {
        id: resizing

        target: tabClip
        property: "height"
        onRunningChanged: {
            if (!running)
                root.heldHeight = 0;
        }
    }

    Config.Theme {
        id: theme
    }

    Timer {
        interval: 60 * 1000
        repeat: true
        running: root.open
        onTriggered: root.today = new Date()
    }

    Column {
        id: content

        width: parent.width
        spacing: 10

        Panels.SettingsChoice {
            id: tabChoice

            width: parent.width
            appearance: root.appearance
            options: root.tabs
            value: root.tab
            onChosen: value => root.popups.popupTabChosen(root.popup, value)
        }

        Item {
            id: tabClip

            width: parent.width
            // Cut to the popup while it resizes or the tabs crossfade, so
            // neither tab spills past it.
            clip: resizing.running || crossfade.changing
            Component.onCompleted: height = root.shownTabHeight

            // Crossfades from the tab shown to the one chosen.
            Bar.CapsuleContentTransition {
                id: crossfade

                key: root.tab
                motion: ClockPopupSwitch.crossfadeMotion(root.appearance.motion, root.inside,
                    root.switchAnimates)
            }

            Panels.MonthCalendarView {
                id: calendar

                readonly property var look: ClockPopupSwitch.tabLook(Names.clockPopup.calendar,
                    crossfade.shownKey, crossfade.previousKey, crossfade)

                visible: look.visible
                opacity: look.opacity
                scale: look.scale
                width: parent.width
                appearance: root.appearance
                month: root.shownMonth
                today: root.today
                onMonthShifted: steps => root.shownMonth = MonthCalendar.shifted(root.shownMonth, steps)
                onCurrentMonthChosen: root.shownMonth = MonthCalendar.current(root.today)
            }

            Panels.PomodoroTab {
                id: pomodoroTab

                readonly property var look: ClockPopupSwitch.tabLook(Names.clockPopup.pomodoro,
                    crossfade.shownKey, crossfade.previousKey, crossfade)

                visible: look.visible
                opacity: look.opacity
                scale: look.scale
                width: parent.width
                appearance: root.appearance
                pomodoro: root.pomodoro
                inside: root.inside
            }
        }
    }
}
