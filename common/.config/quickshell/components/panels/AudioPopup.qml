import Quickshell
import Quickshell.Services.Pipewire
import QtQuick
import "." as Panels
import "AudioDevices.js" as AudioDevices
import "../StatusText.js" as StatusText

// The audio popup: a tabbed popup (TabbedPopupBody.qml) of two tabs, Output
// and Input, each the current audio output's or audio input's level and the
// devices to choose the current one from (AudioDeviceTab.qml), Input with a
// live meter of what the input picks up under its level. It opens on
// Output every time. Choosing a device keeps it open; choosing an output or
// changing its volume or mute is a change event, as the volume keys' are,
// while the input's are not.
BarPopup {
    id: root

    // The tab shown: Output each time it opens.
    property string tab: "output"
    readonly property var outputs: AudioDevices.outputs(Pipewire.nodes.values)
    readonly property var inputs: AudioDevices.inputs(Pipewire.nodes.values)
    readonly property real screenHeight: barWindow && barWindow.screen ? barWindow.screen.height : 0
    // What the popup takes above a tab's list besides its level: the tab
    // choice, and about the surface's padding and the room round it.
    readonly property real pinnedHeight: inset * 4 + body.choiceHeight

    popup: "audio"
    popupWidth: 440

    onOpenChanged: {
        if (open)
            tab = "output";
    }

    // Sets `node`'s volume, unmuted, as the slider moved it.
    function setVolume(node, volume) {
        node.audio.muted = false;
        node.audio.volume = volume;
    }

    // Binds the nodes, so their names, media classes, volumes and the
    // defaults are known.
    PwObjectTracker {
        objects: Pipewire.nodes.values
    }

    Panels.TabbedPopupBody {
        id: body

        frame: root
        tabs: [
            { label: "Output", value: "output" },
            { label: "Input", value: "input" }
        ]
        tab: root.tab
        onChosen: tab => root.tab = tab

        Panels.PopupTabPage {
            tab: "output"

            Panels.AudioDeviceTab {
                appearance: root.appearance
                devices: root.outputs
                current: Pipewire.defaultAudioSink
                icon: "󰕾"
                mutedIcon: "󰖁"
                noneText: "No audio outputs"
                deviceIcon: device => StatusText.audioOutputIcon(device)
                screenHeight: root.screenHeight
                pinnedHeight: root.pinnedHeight

                onChosen: device => {
                    Pipewire.preferredDefaultAudioSink = device;
                    root.popups.audioOutputSelected(device);
                }
                onVolumeAdjusted: volume => {
                    root.setVolume(current, volume);
                    root.popups.audioOutputVolumeAdjusted(volume, false);
                }
                onMuteToggled: {
                    audio.muted = !audio.muted;
                    root.popups.audioOutputVolumeAdjusted(audio.volume, audio.muted);
                }
            }
        }

        Panels.PopupTabPage {
            id: inputPage

            tab: "input"

            // Reads the audio input's peaks for the meter, only while this
            // tab is shown in the open popup and the input isn't muted; it
            // follows the input when it changes. Its stream is a monitor
            // (stream.monitor), which the privacy indicator doesn't count.
            PwNodePeakMonitor {
                id: inputPeak

                node: Pipewire.defaultAudioSource
                enabled: AudioDevices.meterListens(inputPage.shown, root.open, Pipewire.defaultAudioSource)
            }

            Panels.AudioDeviceTab {
                appearance: root.appearance
                devices: root.inputs
                current: Pipewire.defaultAudioSource
                icon: "󰍬"
                mutedIcon: "󰍭"
                noneText: "No audio inputs"
                deviceIcon: device => StatusText.audioInputIcon(device)
                screenHeight: root.screenHeight
                pinnedHeight: root.pinnedHeight
                metered: true
                meterLevel: inputPeak.peak

                onChosen: device => Pipewire.preferredDefaultAudioSource = device
                onVolumeAdjusted: volume => root.setVolume(current, volume)
                onMuteToggled: audio.muted = !audio.muted
            }
        }
    }
}
