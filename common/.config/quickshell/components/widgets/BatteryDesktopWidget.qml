import Quickshell.Io
import Quickshell.Services.UPower
import QtQuick
import "BatteryDesktop.js" as BatteryDesktop

// The Battery desktop widget: the charge, whether it charges, the time to
// full or to empty and the power profile. Not there without a battery.
DesktopCard {
    id: batteryCard

    readonly property var battery: UPower.displayDevice
    // Whether power-profiles-daemon answers: PowerProfiles has a profile
    // even without it, so it is asked once while the widget is on.
    property bool profilesAvailable: false
    readonly property var look: BatteryDesktop.shown(battery)
        ? BatteryDesktop.look(battery, UPowerDeviceState,
            profilesAvailable ? PowerProfiles.profile : null, PowerProfile)
        : null
    readonly property bool charging: !!battery && battery.state === UPowerDeviceState.Charging

    widget: "battery"
    active: desktop.battery.enabled && look !== null
    width: 178
    height: 96

    Process {
        running: batteryCard.desktop.battery.enabled && !batteryCard.profilesAvailable
        command: ["powerprofilesctl", "get"]
        stdout: SplitParser {
            onRead: data => {
                if (data.trim() !== "")
                    batteryCard.profilesAvailable = true;
            }
        }
    }

    Column {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 5

        ShellText {
            text: "BATTERY"
            color: batteryCard.theme.textMuted
            font.pixelSize: batteryCard.appearance.textSize - 3
            font.bold: true
        }

        ShellText {
            width: parent.width
            textFormat: Text.StyledText
            text: batteryCard.look
                ? "<font color=\"" + (batteryCard.charging ? batteryCard.theme.yellow : batteryCard.theme.green)
                    + "\">" + batteryCard.look.icon + "</font>  " + batteryCard.look.charge
                    + "  " + batteryCard.look.state
                : ""
            color: batteryCard.theme.text
            elide: Text.ElideRight
            font.pixelSize: batteryCard.appearance.textSize - 2
        }

        ShellText {
            width: parent.width
            text: batteryCard.look && batteryCard.look.time !== "" ? "󰔟  " + batteryCard.look.time : ""
            color: batteryCard.theme.text
            elide: Text.ElideRight
            font.pixelSize: batteryCard.appearance.textSize - 2
        }

        ShellText {
            width: parent.width
            text: batteryCard.look && batteryCard.look.profile !== "" ? "󰓅  " + batteryCard.look.profile : ""
            color: batteryCard.theme.text
            elide: Text.ElideRight
            font.pixelSize: batteryCard.appearance.textSize - 2
        }
    }
}
