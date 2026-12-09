import Quickshell.Io
import QtQuick
import "Disks.js" as Disks
import "../../services/Assign.js" as Assign

// The Disks desktop widget: a bar per disk, with where it's mounted and how
// much of it is used, read from df every minute while it is on. Only real
// devices count, each once (Disks.js).
DesktopCard {
    id: disksCard

    property var disks: []

    widget: "disks"
    active: desktop.disks.enabled && disks.length > 0
    width: 222
    height: disksColumn.implicitHeight + 20

    Timer {
        interval: 60000
        running: disksCard.desktop.disks.enabled
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!disksQuery.running)
                disksQuery.running = true;
        }
    }

    Process {
        id: disksQuery

        command: Disks.command
        stdout: StdioCollector {
            onStreamFinished: Assign.ifChanged(disksCard, "disks", Disks.disksFrom(text))
        }
    }

    Column {
        id: disksColumn

        x: 10
        y: 10
        width: parent.width - 20
        spacing: 6

        ShellText {
            text: "DISKS"
            color: disksCard.theme.textMuted
            font.pixelSize: disksCard.appearance.textSize - 3
            font.bold: true
        }

        Repeater {
            model: disksCard.disks

            delegate: Column {
                id: diskRow

                required property var modelData

                width: disksColumn.width
                spacing: 3

                Item {
                    width: parent.width
                    height: mountText.implicitHeight

                    ShellText {
                        id: mountText

                        width: parent.width - usageText.implicitWidth - 8
                        text: "󰋊  " + diskRow.modelData.mount
                        color: disksCard.theme.text
                        elide: Text.ElideMiddle
                        font.pixelSize: disksCard.appearance.textSize - 3
                    }

                    ShellText {
                        id: usageText

                        anchors.right: parent.right
                        text: Disks.usageText(diskRow.modelData)
                        color: disksCard.theme.textMuted
                        font.pixelSize: disksCard.appearance.textSize - 4
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 5
                    radius: height / 2
                    color: disksCard.theme.backgroundSecondary

                    Rectangle {
                        width: parent.width * Disks.usedFraction(diskRow.modelData)
                        height: parent.height
                        radius: parent.radius
                        color: Disks.usedFraction(diskRow.modelData) >= 0.9
                            ? disksCard.theme.red : disksCard.theme.accent
                    }
                }
            }
        }
    }
}
