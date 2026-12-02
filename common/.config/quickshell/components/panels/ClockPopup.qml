import QtQuick
import "." as Panels
import "../../config" as Config
import "ClockPopupNames.js" as Names
import "ClockPopupTabs.js" as ClockPopupTabs
import "MonthCalendar.js" as MonthCalendar

// The clock popup, which both the clock and the pomodoro open: a tabbed
// popup (TabbedPopupBody.qml) of two tabs, the month calendar and the
// pomodoro. Which tab it shows is kept with which popup is open
// (OpenPopup.js), so it opens on the clicked element's tab and the element
// of the shown tab closes it. It takes the shown tab's height; switching
// tabs while open crossfades as the popup resizes to the new one, and
// opening on a tab, or under Reduce motion, it switches at once.
BarPopup {
    id: root

    required property var pomodoro

    // The month the calendar shows, { year, month }: the current one each
    // time it opens; switching tabs keeps it.
    property var shownMonth: MonthCalendar.current(new Date())
    // Today, for the calendar's highlight: kept current while open.
    property date today: new Date()

    popup: Names.clockPopup.popup
    popupWidth: 320

    onOpenChanged: {
        if (open) {
            today = new Date();
            shownMonth = MonthCalendar.current(today);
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

    // The tab is the one kept with the open popup, so the clock and the
    // pomodoro open it on theirs; the pomodoro's tab carries its countdown
    // while one is started (ClockPopupTabs.js).
    Panels.TabbedPopupBody {
        frame: root
        tabs: ClockPopupTabs.tabs(root.pomodoro, theme)
        tab: root.popups.activeTab
        onChosen: tab => root.popups.popupTabChosen(root.popup, tab)

        Panels.PopupTabPage {
            tab: Names.clockPopup.calendar

            Panels.MonthCalendarView {
                width: parent.width
                appearance: root.appearance
                month: root.shownMonth
                today: root.today
                onMonthShifted: steps => root.shownMonth = MonthCalendar.shifted(root.shownMonth, steps)
                onCurrentMonthChosen: root.shownMonth = MonthCalendar.current(root.today)
            }
        }

        Panels.PopupTabPage {
            tab: Names.clockPopup.pomodoro

            Panels.PomodoroTab {
                width: parent.width
                appearance: root.appearance
                pomodoro: root.pomodoro
                inside: root.inside
            }
        }
    }
}
