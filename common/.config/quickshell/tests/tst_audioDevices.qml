import QtQuick
import QtTest
import "../components/panels/AudioDevices.js" as AudioDevices

// The audio popup lists the audio outputs and the audio inputs to choose the
// current one from, out of every PipeWire node: devices only, never an app's
// stream (a playing stream is sink-flagged too, like an output).
TestCase {
    name: "AudioDevices"

    function node(id, mediaClass, fields) {
        return Object.assign({
            id: id,
            isSink: mediaClass.indexOf("Sink") >= 0 || mediaClass === "Stream/Output/Audio",
            isStream: mediaClass.indexOf("Stream/") === 0,
            properties: { "media.class": mediaClass }
        }, fields || {});
    }

    // As on a laptop with a headset: two outputs, a microphone, a noise
    // filter's virtual input, a camera, Chrome playing and cava listening.
    function nodes() {
        return [
            node(46, "Audio/Sink"),
            node(37, "Audio/Source"),
            node(95, "Video/Source"),
            node(106, "Stream/Output/Audio"),
            node(63, "Audio/Sink"),
            node(119, "Stream/Input/Audio"),
            node(68, "Audio/Source/Virtual")
        ];
    }

    function ids(list) {
        return list.map(entry => entry.id);
    }

    function test_theOutputsAreTheSinksThatAreNotStreams() {
        compare(ids(AudioDevices.outputs(nodes())), [46, 63]);
    }

    // A virtual input (a noise filter's) is one too; a camera or an app
    // recording (cava here) is not.
    function test_theInputsAreTheAudioSources() {
        compare(ids(AudioDevices.inputs(nodes())), [37, 68]);
    }

    // A tab grows up to 60% of the screen height, then its list scrolls under
    // what is pinned above it (the tab choice, the level): on a 1080 px
    // screen, 648 px in all.
    function test_aShortListTakesItsOwnHeight() {
        compare(AudioDevices.listHeight(200, 1080, 120), 200);
    }

    function test_aLongListScrollsInWhatThePinnedPartsLeave() {
        compare(AudioDevices.listHeight(900, 1080, 120), 528);
    }

    function test_whatIsPinnedNeverLeavesLessThanNoList() {
        compare(AudioDevices.listHeight(900, 100, 120), 0);
    }

    // Before the popup knows its screen, the list isn't cut.
    function test_withoutAScreenTheListTakesItsOwnHeight() {
        compare(AudioDevices.listHeight(900, 0, 120), 900);
    }

    // Until a node is bound its properties are unknown: it isn't an input yet.
    function test_aNodeWithoutPropertiesIsNoInput() {
        compare(ids(AudioDevices.inputs([{ id: 1, isSink: false, isStream: false }])), []);
    }

    // The Input tab's meter listens to the audio input only while that tab
    // is shown in the open popup and the input isn't muted.
    function test_theMeterListensOnlyToAShownUnmutedInput_data() {
        const mic = { audio: { muted: false } };
        return [
            { tag: "shown and open", shown: true, open: true, input: mic, listens: true },
            { tag: "popup closed", shown: true, open: false, input: mic, listens: false },
            { tag: "on the Output tab", shown: false, open: true, input: mic, listens: false },
            { tag: "input muted", shown: true, open: true, input: { audio: { muted: true } }, listens: false },
            { tag: "no input", shown: true, open: true, input: null, listens: false },
            { tag: "input not bound yet", shown: true, open: true, input: { audio: null }, listens: false }
        ];
    }

    function test_theMeterListensOnlyToAShownUnmutedInput(data) {
        compare(AudioDevices.meterListens(data.shown, data.open, data.input), data.listens);
    }
}
