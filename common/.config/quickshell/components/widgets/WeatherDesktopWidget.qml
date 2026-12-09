import Quickshell.Io
import QtQuick

// The Weather desktop widget: the sky and temperature at its location, from
// wttr.in every 15 minutes while it is on.
DesktopCard {
    id: weatherCard

    property string weather: "Weather unavailable"

    widget: "weather"
    width: 222
    height: 62

    Timer {
        interval: 900000
        running: weatherCard.active
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!weatherQuery.running)
                weatherQuery.running = true;
        }
    }

    Process {
        id: weatherQuery

        command: ["curl", "-fsSL", "--max-time", "5",
            "https://wttr.in/" + encodeURIComponent(weatherCard.desktop.weather.location) + "?format=%C+%t"]
        stdout: SplitParser {
            onRead: data => weatherCard.weather = data.trim() || "Weather unavailable"
        }
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0)
                weatherCard.weather = "Weather unavailable";
        }
    }

    Column {
        anchors.centerIn: parent
        spacing: 3

        ShellText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: weatherCard.desktop.weather.location.toUpperCase()
            color: weatherCard.theme.textMuted
            font.pixelSize: weatherCard.appearance.textSize - 4
            font.bold: true
        }

        ShellText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: weatherCard.weather
            color: weatherCard.theme.text
            font.pixelSize: weatherCard.appearance.textSize
            font.bold: true
        }
    }
}
