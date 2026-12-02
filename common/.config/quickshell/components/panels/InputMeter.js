.pragma library

// When the audio popup's Input tab meter reads the current audio input:
// pure logic, no Quickshell.

// Whether the meter listens to `input` (the current audio input, a PwNode,
// or null): only while the Input tab is `shown` in the `open` popup and the
// input isn't muted, so nothing monitors it otherwise.
function listens(shown, open, input) {
    return shown === true && open === true && !!input && !!input.audio && !input.audio.muted;
}
