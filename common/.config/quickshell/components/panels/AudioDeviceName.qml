import QtQuick
import "../../config" as Config
import "." as Panels
import "AudioDeviceNames.js" as AudioDeviceNames

// An audio output's or audio input's name in a device list: its label
// (AudioDeviceNames.js), in the accent when highlighted, over its muted
// port. `rowHeight` is the height of a row that
// fits it, taller when the port shows.
Column {
    id: deviceName

    required property var appearance
    property var device: null
    property bool highlighted: false
    property int labelSize: appearance.textSize
    readonly property string port: AudioDeviceNames.port(device)
    readonly property int rowHeight: port !== "" ? 42 : 36

    Config.Theme {
        id: theme
    }

    Panels.ShellText {
        width: parent.width
        text: AudioDeviceNames.label(deviceName.device)
        color: deviceName.highlighted ? theme.accent : theme.text
        elide: Text.ElideRight
        font.pixelSize: deviceName.labelSize
    }

    Panels.ShellText {
        width: parent.width
        visible: text !== ""
        text: deviceName.port
        color: theme.textMuted
        elide: Text.ElideRight
        font.pixelSize: deviceName.appearance.textSize - 3
    }
}
