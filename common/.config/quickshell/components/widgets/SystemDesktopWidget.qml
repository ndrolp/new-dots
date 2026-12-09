import QtQuick

// The System desktop widget: CPU, memory and temperature.
DesktopCard {
    id: systemCard

    required property var systemMonitor

    widget: "system"
    width: 178
    height: 96

    Column {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 5

        ShellText {
            text: "SYSTEM"
            color: systemCard.theme.textMuted
            font.pixelSize: systemCard.appearance.textSize - 3
            font.bold: true
        }

        ShellText {
            text: "󰻠  CPU  " + Math.round(systemCard.systemMonitor.cpuUsage) + "%"
            color: systemCard.theme.text
            font.pixelSize: systemCard.appearance.textSize - 2
        }

        ShellText {
            text: "󰍛  RAM  " + Math.round(systemCard.systemMonitor.memoryUsage) + "%"
            color: systemCard.theme.text
            font.pixelSize: systemCard.appearance.textSize - 2
        }

        ShellText {
            text: "󰔏  " + Math.round(systemCard.systemMonitor.temperature) + "°C"
            color: systemCard.theme.text
            font.pixelSize: systemCard.appearance.textSize - 2
        }
    }
}
