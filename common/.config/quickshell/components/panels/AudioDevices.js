.pragma library
.import "../AudioNodes.js" as AudioNodes

// Which PipeWire nodes the audio popup lists to choose the current audio
// output and audio input from: pure logic, no Quickshell. What makes a node
// an output or an input is AudioNodes.js's; both are named as
// AudioDeviceNames.js names a device.

// The audio outputs, in the order the nodes come (AudioNodes.isOutput).
function outputs(nodes) {
    return (nodes || []).filter(AudioNodes.isOutput);
}

// The audio inputs, in the order the nodes come (AudioNodes.isInput).
function inputs(nodes) {
    return (nodes || []).filter(AudioNodes.isInput);
}
