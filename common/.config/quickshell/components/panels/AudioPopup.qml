import Quickshell
import Quickshell.Services.Pipewire
import QtQuick
import "." as Panels
import "AudioDevices.js" as AudioDevices
import "AudioPopupNames.js" as Names
import "AppStreams.js" as AppStreams
import "AudioVolume.js" as AudioVolume
import "InputMeter.js" as InputMeter
import "../StatusText.js" as StatusText

// The audio popup: a tabbed popup (TabbedPopupBody.qml) of two tabs, Output
// and Input, each the current audio output's or audio input's level, the
// devices to choose the current one from and the apps playing or recording
// (AudioDeviceTab.qml), Input with a live meter of what the input picks up
// under its level. It opens on Output every time. Choosing a device keeps it
// open; choosing an output or changing its volume or mute is a change
// event, as the volume keys' are, while the input's and an app's are not.
BarPopup {
    id: root

    // The tab shown: Output each time it opens.
    property string tab: Names.audioPopup.defaultTab
    readonly property var outputs: AudioDevices.outputs(Pipewire.nodes.values)
    readonly property var inputs: AudioDevices.inputs(Pipewire.nodes.values)
    // The links between nodes, and whether each is active (a paused
    // player's are not), for the app streams (AppStreams.js). Links, not
    // link groups: a group's state stays unlinked, a bound link's is known.
    readonly property var streamLinks: Pipewire.links.values.filter(link => link.source && link.target)
        .map(link => ({ source: link.source.id, target: link.target.id, active: link.state === PwLinkState.Active }))
    readonly property var playingApps: AppStreams.playing(Pipewire.nodes.values, streamLinks)
    readonly property var recordingApps: AppStreams.recording(Pipewire.nodes.values, streamLinks)
    readonly property real screenHeight: barWindow && barWindow.screen ? barWindow.screen.height : 0
    // What the popup takes above a tab's list besides its level: the
    // frame's padding and room (PopupFrame.framingHeight) and the tab choice.
    readonly property real pinnedHeight: framingHeight + body.choiceHeight

    popup: Names.audioPopup.popup
    popupWidth: 440

    onOpenChanged: {
        if (open)
            tab = Names.audioPopup.defaultTab;
    }

    // Binds the nodes, so their names, media classes, volumes and the
    // defaults are known.
    PwObjectTracker {
        objects: Pipewire.nodes.values
    }

    // Binds the links while the popup is open, so their states are known.
    PwObjectTracker {
        objects: root.open ? Pipewire.links.values : []
    }

    Panels.TabbedPopupBody {
        id: body

        frame: root
        tabs: [
            { label: "Output", value: Names.audioPopup.output },
            { label: "Input", value: Names.audioPopup.input }
        ]
        tab: root.tab
        onChosen: tab => root.tab = tab

        Panels.PopupTabPage {
            tab: Names.audioPopup.output

            Panels.AudioDeviceTab {
                appearance: root.appearance
                devices: root.outputs
                current: Pipewire.defaultAudioSink
                icon: "󰕾"
                mutedIcon: "󰖁"
                noneText: "No audio outputs"
                deviceIcon: device => StatusText.audioOutputIcon(device)
                apps: root.playingApps
                noAppsText: "No apps playing"
                screenHeight: root.screenHeight
                pinnedHeight: root.pinnedHeight

                onChosen: device => {
                    Pipewire.preferredDefaultAudioSink = device;
                    root.popups.audioOutputSelected(device);
                }
                onVolumeAdjusted: volume => {
                    AudioVolume.setVolume([audio], volume);
                    root.popups.audioOutputVolumeAdjusted(volume, false);
                }
                onMuteToggled: {
                    AudioVolume.toggleMuted([audio]);
                    root.popups.audioOutputVolumeAdjusted(audio.volume, audio.muted);
                }
            }
        }

        Panels.PopupTabPage {
            id: inputPage

            tab: Names.audioPopup.input

            // Reads the audio input's peaks for the meter, only while this
            // tab is shown in the open popup and the input isn't muted; it
            // follows the input when it changes. Its stream is a monitor
            // (stream.monitor), which the privacy indicator doesn't count.
            PwNodePeakMonitor {
                id: inputPeak

                node: Pipewire.defaultAudioSource
                enabled: InputMeter.listens(inputPage.shown, root.open, Pipewire.defaultAudioSource)
            }

            Panels.AudioDeviceTab {
                appearance: root.appearance
                devices: root.inputs
                current: Pipewire.defaultAudioSource
                icon: "󰍬"
                mutedIcon: "󰍭"
                noneText: "No audio inputs"
                deviceIcon: device => StatusText.audioInputIcon(device)
                apps: root.recordingApps
                noAppsText: "No apps recording"
                screenHeight: root.screenHeight
                pinnedHeight: root.pinnedHeight
                metered: true
                meterLevel: inputPeak.peak

                onChosen: device => Pipewire.preferredDefaultAudioSource = device
                onVolumeAdjusted: volume => AudioVolume.setVolume([audio], volume)
                onMuteToggled: AudioVolume.toggleMuted([audio])
            }
        }
    }
}
