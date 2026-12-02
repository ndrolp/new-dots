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

    // Until a node is bound its properties are unknown: it isn't an input yet.
    function test_aNodeWithoutPropertiesIsNoInput() {
        compare(ids(AudioDevices.inputs([{ id: 1, isSink: false, isStream: false }])), []);
    }
}
