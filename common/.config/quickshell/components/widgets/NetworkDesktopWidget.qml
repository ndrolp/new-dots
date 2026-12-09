import Quickshell.Networking
import QtQuick

// The Network desktop widget: whether the Wi-Fi is connected, the download
// and upload rates, and their last minute as a graph.
DesktopCard {
    id: networkCard

    required property var systemMonitor

    readonly property var wifi: {
        const devices = Networking.devices.values;
        return devices.find(device => DeviceType.toString(device.type) === "Wifi") || null;
    }
    readonly property bool connected: !!wifi && wifi.connected

    widget: "network"
    width: 206
    height: 116

    Column {
        id: networkColumn

        anchors.fill: parent
        anchors.margins: 10
        spacing: 5

        ShellText {
            width: parent.width
            text: networkCard.connected ? "󰤨  CONNECTED" : "󰤮  NETWORK"
            color: networkCard.connected ? networkCard.theme.purple : networkCard.theme.textMuted
            elide: Text.ElideRight
            font.pixelSize: networkCard.appearance.textSize - 3
            font.bold: true
        }

        // The arrows take their line's color, so they read as the graph's
        // legend.
        ShellText {
            textFormat: Text.StyledText
            text: "<font color=\"" + networkCard.theme.green + "\">󰇚</font>  "
                + networkCard.systemMonitor.formatRate(networkCard.systemMonitor.networkDownloadRate)
                + "    <font color=\"" + networkCard.theme.blue + "\">󰕒</font>  "
                + networkCard.systemMonitor.formatRate(networkCard.systemMonitor.networkUploadRate)
            color: networkCard.theme.text
            font.pixelSize: networkCard.appearance.textSize - 3
        }

        NetworkRateGraph {
            width: parent.width
            height: networkColumn.height - y
            download: networkCard.systemMonitor.networkDownloadHistory
            upload: networkCard.systemMonitor.networkUploadHistory
            downloadColor: networkCard.theme.green
            uploadColor: networkCard.theme.blue
        }
    }
}
