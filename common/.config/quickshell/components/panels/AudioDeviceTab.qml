import QtQuick
import "../../config" as Config
import "." as Panels
import "AudioDeviceNames.js" as AudioDeviceNames
import "AudioTabLayout.js" as AudioTabLayout
import "../Clamp.js" as Clamp
import "../VolumeText.js" as VolumeText

// One tab of the audio popup, the audio outputs' or the audio inputs': the
// current device's level (its volume from 0 to 100%, muted by clicking its
// icon, then "Muted" in grey), on the Input tab a thin meter of what the
// input picks up under it (empty and grey while muted), then the devices to
// choose the current one from, the current one in the accent, then the app
// streams using them (AppStreamList.qml). The level and the meter stay
// pinned at the top; the list, apps included, grows until the popup is as
// tall as AudioTabLayout.listHeight lets it, then scrolls.
Column {
    id: tab

    required property var appearance
    // The devices to choose from (PwNodes), and the current one, or null.
    property var devices: []
    property var current: null
    // The level's icon, as it is and while muted.
    property string icon: ""
    property string mutedIcon: ""
    // What the level says without a current device, and the list without
    // any device.
    property string noneText: ""
    // A device's icon in the list (StatusText.audioOutputIcon, audioInputIcon).
    property var deviceIcon: device => ""
    // The apps playing on the outputs or recording from the inputs
    // (AppStreams.js), and what the list says without any.
    property var apps: []
    property string noAppsText: ""
    // The screen's height, and what the popup takes above the list besides
    // the level (its frame, the tab choice), for the list's height.
    property real screenHeight: 0
    property real pinnedHeight: 0
    // Whether it shows the meter, and the input's peak it shows, from 0 to 1.
    property bool metered: false
    property real meterLevel: 0

    readonly property var audio: current && current.audio ? current.audio : null

    signal chosen(var device)
    signal volumeAdjusted(real volume)
    signal muteToggled()

    width: parent ? parent.width : 0
    spacing: 10

    Config.Theme {
        id: theme
    }

    Panels.ControlSlider {
        id: level

        width: parent.width
        appearance: tab.appearance
        label: tab.current ? AudioDeviceNames.label(tab.current) : tab.noneText
        icon: tab.audio && tab.audio.muted ? tab.mutedIcon : tab.icon
        accentColor: theme.blue
        valueText: tab.audio ? VolumeText.level(tab.audio.volume, tab.audio.muted) : ""
        iconTappable: tab.audio !== null
        enabled: tab.audio !== null
        from: 0
        to: 1
        value: tab.audio && !tab.audio.muted ? tab.audio.volume : 0
        onAdjusted: position => tab.volumeAdjusted(position)
        onIconTapped: tab.muteToggled()
    }

    // The meter: a thin track filled up to the input's peak; while the input
    // is muted (or there is none) the track is empty and greyed out.
    Rectangle {
        id: meter

        objectName: "meter"
        readonly property bool muted: !tab.audio || tab.audio.muted

        visible: tab.metered
        width: parent.width
        height: 4
        radius: 2
        color: muted ? theme.textMuted : theme.backgroundSecondary
        opacity: muted ? 0.4 : 1

        Rectangle {
            objectName: "meterFill"

            visible: !meter.muted
            width: meter.muted ? 0 : parent.width * Clamp.unit(tab.meterLevel)
            height: parent.height
            radius: parent.radius
            color: theme.blue
        }
    }

    Flickable {
        width: parent.width
        height: AudioTabLayout.listHeight(deviceRows.implicitHeight, tab.screenHeight,
            tab.pinnedHeight + level.height + tab.spacing
                + (tab.metered ? meter.height + tab.spacing : 0))
        contentWidth: width
        contentHeight: deviceRows.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Column {
            id: deviceRows

            width: parent.width
            spacing: 2

            Panels.PopupLabel {
                visible: tab.devices.length === 0
                appearance: tab.appearance
                text: tab.noneText
            }

            Repeater {
                model: tab.devices

                delegate: PopupRow {
                    required property var modelData

                    readonly property bool selected: tab.current === modelData

                    appearance: tab.appearance
                    width: deviceRows.width
                    height: deviceName.rowHeight

                    Panels.ShellText {
                        id: deviceIconLabel

                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        width: 20
                        horizontalAlignment: Text.AlignHCenter
                        text: tab.deviceIcon(modelData)
                        color: parent.selected ? theme.accent : theme.textMuted
                        font.pixelSize: 16
                    }

                    Panels.AudioDeviceName {
                        id: deviceName

                        anchors.left: deviceIconLabel.right
                        anchors.leftMargin: 10
                        anchors.right: parent.right
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        appearance: tab.appearance
                        device: modelData
                        highlighted: parent.selected
                        labelSize: tab.appearance.textSize - 1
                    }

                    TapHandler {
                        onTapped: tab.chosen(modelData)
                    }
                }
            }

            Panels.AppStreamList {
                width: parent.width
                topPadding: 10
                appearance: tab.appearance
                apps: tab.apps
                emptyText: tab.noAppsText
            }
        }
    }
}
