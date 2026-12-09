import QtQuick
import "SystemDesktop.js" as SystemDesktop

// The System desktop widget: a tile per metric, each in its own colour with
// the last minute of it as a graph behind its value: CPU (blue), memory
// (purple), CPU temperature (orange) and, where nvidia-smi reads one, the GPU
// (green). A tile turns yellow while its metric is busy and red while it is
// high (SystemDesktop.level). Above them, the uptime; below, the load against
// the CPU's cores and the swap in use.
DesktopCard {
    id: systemCard

    required property var systemMonitor

    readonly property var monitor: systemMonitor
    readonly property bool hasGpu: monitor.gpuUsage >= 0
    readonly property real tileWidth: (width - 20 - tiles.spacing) / 2
    readonly property string footerText: [
        SystemDesktop.loadText(monitor.loadAverage, monitor.cpuCores),
        SystemDesktop.swapText(monitor.swapUsedGiB, monitor.swapTotalGiB)
    ].filter(part => part !== "").join("   ")

    widget: "system"
    width: 250
    height: content.implicitHeight + 20

    Column {
        id: content

        x: 10
        y: 10
        width: parent.width - 20
        spacing: 8

        Item {
            width: parent.width
            height: titleText.implicitHeight

            ShellText {
                id: titleText

                text: "SYSTEM"
                color: systemCard.theme.textMuted
                font.pixelSize: systemCard.appearance.textSize - 3
                font.bold: true
            }

            ShellText {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: "󰔟  up " + systemCard.monitor.formatUptime()
                color: systemCard.theme.textMuted
                font.pixelSize: systemCard.appearance.textSize - 4
            }
        }

        Flow {
            id: tiles

            width: parent.width
            spacing: 6

            SystemTile {
                card: systemCard
                icon: "󰻠"
                label: "CPU"
                value: Math.round(systemCard.monitor.cpuUsage) + "%"
                detail: systemCard.monitor.cpuCores > 0 ? systemCard.monitor.cpuCores + " cores" : ""
                fraction: systemCard.monitor.cpuUsage / 100
                baseColor: systemCard.theme.blue
                history: systemCard.monitor.cpuHistory
            }

            SystemTile {
                card: systemCard
                icon: "󰍛"
                label: "RAM"
                value: Math.round(systemCard.monitor.memoryUsage) + "%"
                detail: SystemDesktop.gibText(systemCard.monitor.memoryUsedGiB, systemCard.monitor.memoryTotalGiB)
                fraction: systemCard.monitor.memoryUsage / 100
                baseColor: systemCard.theme.purple
                history: systemCard.monitor.memoryHistory
            }

            SystemTile {
                card: systemCard
                // Alone on its row without a GPU tile, it takes the whole row.
                width: systemCard.hasGpu ? systemCard.tileWidth : tiles.width
                icon: "󰔏"
                label: "TEMP"
                value: Math.round(systemCard.monitor.temperature) + "°C"
                fraction: SystemDesktop.temperatureFraction(systemCard.monitor.temperature)
                baseColor: systemCard.theme.orange
                history: systemCard.monitor.temperatureHistory
                low: SystemDesktop.coolCelsius
                high: SystemDesktop.hotCelsius
            }

            SystemTile {
                card: systemCard
                visible: systemCard.hasGpu
                icon: "󰢮"
                label: "GPU"
                value: Math.round(Math.max(0, systemCard.monitor.gpuUsage)) + "%"
                detail: Math.round(systemCard.monitor.gpuTemperature) + "°C"
                fraction: Math.max(0, systemCard.monitor.gpuUsage) / 100
                baseColor: systemCard.theme.green
            }
        }

        ShellText {
            width: parent.width
            text: systemCard.footerText
            visible: text !== ""
            color: systemCard.theme.textMuted
            elide: Text.ElideRight
            font.pixelSize: systemCard.appearance.textSize - 4
        }
    }
}
