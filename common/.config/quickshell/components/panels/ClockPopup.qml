import QtQuick
import "." as Panels
import "../../config" as Config
import "ClockPopupNames.js" as Names
import "ClockPopupTabs.js" as ClockPopupTabs
import "MonthCalendar.js" as MonthCalendar

// The clock popup, which both the clock and the pomodoro open: a segmented
// choice of two tabs, the month calendar and the pomodoro. Which tab it
// shows is kept with which popup is open (OpenPopup.js), so it opens on the
// clicked element's tab and the element of the shown tab closes it. It takes
// the shown tab's height, growing or shrinking to it as it switches.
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
    readonly property real shownTabHeight: tab === Names.clockPopup.pomodoro
        ? pomodoroTab.implicitHeight : calendar.implicitHeight
    // Switching tabs while shown animates; opening doesn't (the reveal covers
    // it), nor does anything under Reduce motion.
    readonly property bool animatesHeight: open && reveal === 1 && appearance.motion.long > 0

    popup: Names.clockPopup.popup
    popupWidth: 320

    onOpenChanged: {
        if (open) {
            today = new Date();
            shownMonth = MonthCalendar.current(today);
        }
    }

    // The window takes the larger of both tabs for the whole animation; the
    // surface grows or shrinks inside it.
    onShownTabHeightChanged: {
        if (animatesHeight)
            heldHeight = Math.max(heldHeight, content.height,
                tabChoice.height + content.spacing + shownTabHeight);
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
            height: root.shownTabHeight
            clip: heightAnimation.running

            Behavior on height {
                enabled: root.animatesHeight

                NumberAnimation {
                    id: heightAnimation

                    onRunningChanged: {
                        if (!running)
                            root.heldHeight = 0;
                    }

                    duration: root.appearance.motion.long
                    easing.type: root.appearance.motion.easing
                }
            }

            Panels.MonthCalendarView {
                id: calendar

                visible: root.tab === Names.clockPopup.calendar
                width: parent.width
                appearance: root.appearance
                month: root.shownMonth
                today: root.today
                onMonthShifted: steps => root.shownMonth = MonthCalendar.shifted(root.shownMonth, steps)
                onCurrentMonthChosen: root.shownMonth = MonthCalendar.current(root.today)
            }

            Panels.PomodoroTab {
                id: pomodoroTab

                visible: root.tab === Names.clockPopup.pomodoro
                width: parent.width
                appearance: root.appearance
                pomodoro: root.pomodoro
                inside: root.inside
            }
        }
    }
}
