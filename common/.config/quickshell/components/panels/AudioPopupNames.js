.pragma library

// The audio popup's names, spelled once: its popup id and its two tabs, the
// audio outputs' and the audio inputs' (AudioPopup.qml). `defaultTab` is the
// one it opens on, every time.
const output = "output";

var audioPopup = Object.freeze({
    popup: "audio",
    output: output,
    input: "input",
    defaultTab: output
});
