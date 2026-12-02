.pragma library

// Audio device naming, shared by every place that names an audio output or
// an audio input: pure logic, no Quickshell. Devices are Quickshell PwNode
// objects, or anything with the same `nickname`, `description`, `name` and
// `properties` fields.

// The name to show: the short nickname (PipeWire `node.nick`, e.g. the
// connected monitor or the headset model), else the long description, else
// the internal node name.
function label(device) {
    if (!device)
        return "";
    return String(device.nickname || device.description || device.name || "");
}

// The port the device plays or records through (PipeWire
// `device.profile.description`, e.g. "HDMI / DisplayPort 1 Output", "Analog
// Stereo"): the secondary line under the label in device lists. Empty when
// the device has no port or the port only repeats the label (e.g.
// "Headphones" / "Headphones").
function port(device) {
    if (!device || !device.properties)
        return "";
    const value = String(device.properties["device.profile.description"] || "");
    return value === label(device) ? "" : value;
}
