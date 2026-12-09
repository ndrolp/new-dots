import Quickshell.Services.UPower
import QtQuick
import "BatteryDesktop.js" as BatteryDesktop

// The Battery desktop widget: the charge, whether it charges, the time to
// full or to empty and the power profile. Not there without a battery.
DesktopCard {
    id: batteryCard

    readonly property var battery: UPower.displayDevice
    readonly property var look: BatteryDesktop.shown(battery)
        ? BatteryDesktop.look(battery, UPowerDeviceState, PowerProfiles.profile, PowerProfile)
        : null
    readonly property bool charging: !!battery && battery.state === UPowerDeviceState.Charging

    widget: "battery"
    active: desktop.battery.enabled && look !== null
    width: 178
    height: 96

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
            text: batteryCard.look ? "󰓅  " + batteryCard.look.profile : ""
            color: batteryCard.theme.text
            elide: Text.ElideRight
            font.pixelSize: batteryCard.appearance.textSize - 2
        }
    }
}
