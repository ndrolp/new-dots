import QtQuick
import "../../config" as Config
import "." as Panels
import "MonthCalendar.js" as MonthCalendar

// The clock popup's month calendar: the month and year, the weekday
// initials and six fixed weeks starting on the locale's first day of the
// week (MonthCalendar.js), the neighbouring months' days dimmed and today in
// the accent colour. View only: its days take no clicks.
Column {
    id: root

    required property var appearance
    // The month shown, { year, month }; whoever owns the calendar sets it.
    property var month: MonthCalendar.current(today)
    // Today's date, which it highlights.
    property date today: new Date()
    property var locale: Qt.locale()

    readonly property real cellWidth: width / 7
    readonly property real cellHeight: appearance.textSize + 14

    spacing: 6

    Config.Theme {
        id: theme
    }

    // The month and year.
    Item {
        id: header

        width: parent.width
        height: title.implicitHeight + 4

        Panels.ShellText {
            id: title

            anchors.centerIn: parent
            text: root.locale.standaloneMonthName(root.month.month, Locale.LongFormat)
                + " " + root.month.year
            color: theme.text
            font.pixelSize: root.appearance.textSize
            font.bold: true
        }
    }

    Row {
        width: parent.width

        Repeater {
            model: MonthCalendar.weekdays(root.locale.firstDayOfWeek)

            delegate: Panels.ShellText {
                required property int modelData

                width: root.cellWidth
                horizontalAlignment: Text.AlignHCenter
                text: root.locale.dayName(modelData, Locale.NarrowFormat)
                color: theme.textMuted
                font.pixelSize: root.appearance.textSize - 3
                font.bold: true
            }
        }
    }

    Grid {
        width: parent.width
        columns: 7

        Repeater {
            model: MonthCalendar.days(root.month, root.locale.firstDayOfWeek, root.today)

            delegate: Item {
                required property var modelData

                width: root.cellWidth
                height: root.cellHeight

                Rectangle {
                    anchors.centerIn: parent
                    width: Math.min(parent.width, parent.height) - 2
                    height: width
                    radius: width / 2
                    visible: parent.modelData.today
                    color: theme.highlightFill
                }

                Panels.ShellText {
                    anchors.centerIn: parent
                    text: parent.modelData.day
                    color: parent.modelData.today ? theme.accent
                        : parent.modelData.inMonth ? theme.text : theme.textDisabled
                    font.pixelSize: root.appearance.textSize - 1
                    font.bold: parent.modelData.today
                }
            }
        }
    }
}
