.pragma library

// What a PipeWire node is, spelled once for every place that asks (the audio
// popup's devices and app streams, the privacy indicator): pure logic, no
// Quickshell. Nodes are Quickshell PwNode objects (bound, so their
// `properties` are known), or anything with the same `isStream` and
// `properties` fields; until bound a node is none of these.

// A node's PipeWire `media.class`, "" until it is bound.
function mediaClass(node) {
    return String(((node || {}).properties || {})["media.class"] || "");
}

// An audio output: an audio sink that is a device, a virtual one (a
// filter's) included (PipeWire `media.class` "Audio/Sink" or
// "Audio/Sink/..."). Not an app's playback stream, which PipeWire flags as
// a sink too.
function isOutput(node) {
    return !!node && !node.isStream && isAudioClass(mediaClass(node), "Audio/Sink");
}

// An audio input: an audio source that is a device, a virtual one (a noise
// filter's) included ("Audio/Source" or "Audio/Source/..."). Not a camera (a
// Video/Source) nor an app's recording stream.
function isInput(node) {
    return !!node && !node.isStream && isAudioClass(mediaClass(node), "Audio/Source");
}

function isAudioClass(value, base) {
    return value === base || value.startsWith(base + "/");
}

// The binaries the shell itself runs as.
const shellBinaries = ["quickshell", "qs"];

// The node name of the stream Quickshell's peak monitor (the audio popup's
// input meter) opens.
const peakMonitorName = "quickshell-peak-monitor";

// An app's own stream, playing or recording, not one that only listens for
// levels: cava captures the output (stream.capture.sink), a level meter only
// monitors (stream.monitor), and nothing the shell itself reads counts, the
// input meter included, flagged or not. Nor does the capture half of a
// loopback or filter chain (a noise filter's), which PipeWire marks with
// node.link-group: the app using the filter is what counts.
function isAppStream(node) {
    const properties = (node || {}).properties || {};
    return !!node && node.isStream === true
        && !isSet(properties["stream.capture.sink"])
        && !isSet(properties["stream.monitor"])
        && !properties["node.link-group"]
        && shellBinaries.indexOf(properties["application.process.binary"]) === -1
        && properties["node.name"] !== peakMonitorName;
}

// Whether a PipeWire flag is on: PipeWire gives its properties as strings
// ("true"), pw-dump as booleans.
function isSet(flag) {
    return flag === true || flag === "true";
}
