.pragma library

// Which PipeWire nodes the audio popup lists to choose the current audio
// output and audio input from: pure logic, no Quickshell. Nodes are
// Quickshell PwNode objects (bound, so their `properties` are known), or
// anything with the same `isSink`, `isStream` and `properties` fields. They
// are named as AudioOutputs.js names an output, inputs too.

// The audio outputs: the sinks that are devices. An app's playback stream is
// sink-flagged too (Quickshell's `isSink` is any node with the Sink flag), so
// streams are left out.
function outputs(nodes) {
    return (nodes || []).filter(node => node && node.isSink && !node.isStream);
}

// The share of the screen height a tab of the audio popup grows up to.
const tallestShare = 0.6;

// The height of a tab's list (`contentHeight` tall) on a `screenHeight` tall
// screen, under the `pinnedHeight` of what stays above it (the popup's
// frame, the tab choice, the level): its own, or what is left of the tallest
// share of the screen, where it scrolls. Not cut before the screen is known.
function listHeight(contentHeight, screenHeight, pinnedHeight) {
    if (!(screenHeight > 0))
        return contentHeight;
    return Math.min(contentHeight, Math.max(0, screenHeight * tallestShare - pinnedHeight));
}

// The audio inputs: the audio sources that are devices, a virtual one (a
// noise filter's) included (PipeWire `media.class` "Audio/Source" or
// "Audio/Source/Virtual"). Not a camera (a Video/Source) nor an app's
// recording stream.
function inputs(nodes) {
    return (nodes || []).filter(node => {
        if (!node || node.isStream || !node.properties)
            return false;
        const mediaClass = String(node.properties["media.class"] || "");
        return mediaClass === "Audio/Source" || mediaClass.indexOf("Audio/Source/") === 0;
    });
}

// Whether the Input tab's meter listens to `input` (the current audio input,
// a PwNode, or null): only while that tab is `shown` in the `open` popup and
// the input isn't muted, so nothing monitors it otherwise.
function meterListens(shown, open, input) {
    return shown === true && open === true && !!input && !!input.audio && !input.audio.muted;
}
