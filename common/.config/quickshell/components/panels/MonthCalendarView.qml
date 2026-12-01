import QtQuick
import "../../config" as Config
import ".." as Components
import "." as Panels
import "MonthCalendar.js" as MonthCalendar

// The clock popup's month calendar: the month and year, the weekday
// initials and six fixed weeks starting on the locale's first day of the
// week (MonthCalendar.js), the neighbouring months' days dimmed and today in
// the accent colour. The ‹ › arrows beside the title and the wheel over the
// grid ask for the month before or after; clicking the title, when it shows
// another month than today's, asks for the current one. It only asks:
// whoever owns the calendar changes `month`. Its days take no clicks.
Column {
    id: root

    required property var appearance
    // The month shown, { year, month }; whoever owns the calendar sets it.
    property var month: MonthCalendar.current(today)
    // Today's date, which it highlights.
    property date today: new Date()
    property var locale: Qt.locale()

    // Whether `month` is today's, whose title takes no click.
    readonly property bool showsCurrentMonth: MonthCalendar.same(month, MonthCalendar.current(today))
    readonly property real cellWidth: width / 7
    readonly property real cellHeight: appearance.textSize + 14

    spacing: 6

    // Asks for the month `steps` months after the shown one (before it when
    // negative).
    signal monthShifted(int steps)
    // Asks for the current month.
    signal currentMonthChosen()

    Config.Theme {
        id: theme
    }

    // The month and year, between the arrows.
    Item {
        id: header

        width: parent.width
        height: Math.max(previous.height, titleFill.height)

        Panels.SettingsButton {
            id: previous

            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            width: 32
            appearance: root.appearance
            label: "‹"
            onActivated: root.monthShifted(-1)
        }

        // Today's month shows plain: no hover, no pointing hand.
        Panels.SettingsHoverFill {
            id: titleFill

            objectName: "monthTitle"
            anchors.centerIn: parent
            width: title.implicitWidth + 20
            height: title.implicitHeight + 8
            appearance: root.appearance
            radius: root.appearance.radius
            enabled: !root.showsCurrentMonth
            color: hovering && enabled ? theme.cardHover : "transparent"
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor

            Panels.ShellText {
                id: title

                anchors.centerIn: parent
                text: root.locale.standaloneMonthName(root.month.month, Locale.LongFormat)
                    + " " + root.month.year
                color: theme.text
                font.pixelSize: root.appearance.textSize
                font.bold: true
            }

            TapHandler {
                enabled: titleFill.enabled
                onTapped: root.currentMonthChosen()
            }
        }

        Panels.SettingsButton {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: 32
            appearance: root.appearance
            label: "›"
            onActivated: root.monthShifted(1)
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

        Components.WheelStepHandler {
            onStepped: step => root.monthShifted(step)
        }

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
