import QtQuick

// The Calendar desktop widget: today's weekday and date.
DesktopCard {
    id: calendarCard

    property date currentTime: new Date()

    widget: "calendar"
    width: 204
    height: 74

    Timer {
        interval: 1000
        running: calendarCard.active
        repeat: true
        triggeredOnStart: true
        onTriggered: calendarCard.currentTime = new Date()
    }

    Column {
        anchors.centerIn: parent
        spacing: 4

        ShellText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDate(calendarCard.currentTime, "dddd").toUpperCase()
            color: calendarCard.theme.textMuted
            font.pixelSize: calendarCard.appearance.textSize - 3
            font.bold: true
        }

        ShellText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDate(calendarCard.currentTime, "MMMM d")
            color: calendarCard.theme.text
            font.pixelSize: calendarCard.appearance.textSize + 3
            font.bold: true
        }
    }
}
