import QtQuick
import "../../config" as Config
import "." as Panels
import "AppStreams.js" as AppStreams
import "AudioVolume.js" as AudioVolume
import "../IconSource.js" as IconSource
import "../VolumeText.js" as VolumeText

// The app streams under a tab's devices in the audio popup: a row per app
// (AppStreams.playing or recording), its icon, its name and its volume from
// 0 to 100%, or "Muted" in grey. Moving its slider sets every stream of the
// app; clicking its icon mutes them all, or unmutes them. Without any app,
// `emptyText` in grey.
Column {
    id: list

    required property var appearance
    // The apps, { name, icon, streams } (AppStreams.js).
    property var apps: []
    property string emptyText: ""

    spacing: 8

    Config.Theme {
        id: theme
    }

    Panels.PopupLabel {
        visible: list.apps.length === 0
        appearance: list.appearance
        text: list.emptyText
    }

    Repeater {
        model: list.apps

        delegate: Item {
            id: appRow

            required property var modelData

            readonly property bool muted: AppStreams.muted(modelData)

            width: list.width
            height: appSlider.implicitHeight

            Image {
                id: appIcon

                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: 22
                height: 22
                sourceSize.width: 44
                sourceSize.height: 44
                source: IconSource.forName(appRow.modelData.icon)
                opacity: appRow.muted ? 0.4 : 1

                HoverHandler {
                    cursorShape: Qt.PointingHandCursor
                }

                TapHandler {
                    onTapped: AudioVolume.toggleMuted(AppStreams.audios(appRow.modelData))
                }
            }

            Panels.ControlSlider {
                id: appSlider

                anchors.left: appIcon.right
                anchors.leftMargin: 10
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                appearance: list.appearance
                label: appRow.modelData.name
                icon: ""
                accentColor: theme.blue
                valueText: VolumeText.level(AppStreams.volume(appRow.modelData), appRow.muted)
                from: 0
                to: 1
                value: appRow.muted ? 0 : AppStreams.volume(appRow.modelData)
                onAdjusted: position => AudioVolume.setVolume(AppStreams.audios(appRow.modelData), position)
            }
        }
    }
}
