import QtQuick
import QtTest
import "../components/AudioNodes.js" as AudioNodes

// What a PipeWire node is, spelled once for the audio popup's devices, its
// app streams and the privacy indicator: an audio output, an audio input,
// or an app's own stream.
TestCase {
    name: "AudioNodes"

    function node(mediaClass, properties) {
        return {
            isStream: mediaClass.indexOf("Stream/") === 0,
            properties: Object.assign({ "media.class": mediaClass }, properties || {})
        };
    }

    // A virtual sink (a filter's) is an output too; an app playing, though
    // sink-flagged in PipeWire, is not.
    function test_anOutputIsAnAudioSinkThatIsNoStream_data() {
        return [
            { tag: "sink", node: node("Audio/Sink"), output: true },
            { tag: "virtual sink", node: node("Audio/Sink/Virtual"), output: true },
            { tag: "app playing", node: node("Stream/Output/Audio"), output: false },
            { tag: "source", node: node("Audio/Source"), output: false },
            { tag: "video sink", node: node("Video/Sink"), output: false },
            { tag: "not bound yet", node: { isStream: false }, output: false }
        ];
    }

    function test_anOutputIsAnAudioSinkThatIsNoStream(data) {
        compare(AudioNodes.isOutput(data.node), data.output);
    }

    // A noise filter's virtual source is an input too; a camera, a monitor
    // of a sink or an app recording is not.
    function test_anInputIsAnAudioSourceThatIsNoStream_data() {
        return [
            { tag: "source", node: node("Audio/Source"), input: true },
            { tag: "virtual source", node: node("Audio/Source/Virtual"), input: true },
            { tag: "camera", node: node("Video/Source"), input: false },
            { tag: "app recording", node: node("Stream/Input/Audio"), input: false },
            { tag: "sink", node: node("Audio/Sink"), input: false },
            { tag: "not bound yet", node: { isStream: false }, input: false }
        ];
    }

    function test_anInputIsAnAudioSourceThatIsNoStream(data) {
        compare(AudioNodes.isInput(data.node), data.input);
    }

    // An app's own stream, playing or recording; never what the shell reads
    // (cava, a level meter, the input meter) nor a filter chain's half.
    function test_anAppStreamIsAnAppsOwn_data() {
        return [
            { tag: "playing", node: node("Stream/Output/Audio", { "application.process.binary": "chrome" }), app: true },
            { tag: "recording", node: node("Stream/Input/Audio", { "application.process.binary": "obs" }), app: true },
            { tag: "cava", node: node("Stream/Input/Audio", { "stream.capture.sink": "true" }), app: false },
            { tag: "level meter", node: node("Stream/Input/Audio", { "stream.monitor": true }), app: false },
            { tag: "filter chain", node: node("Stream/Input/Audio", { "node.link-group": "filter-chain-1" }), app: false },
            { tag: "the shell", node: node("Stream/Output/Audio", { "application.process.binary": "quickshell" }), app: false },
            { tag: "input meter", node: node("Stream/Input/Audio", { "node.name": "quickshell-peak-monitor" }), app: false },
            { tag: "device", node: node("Audio/Sink"), app: false }
        ];
    }

    function test_anAppStreamIsAnAppsOwn(data) {
        compare(AudioNodes.isAppStream(data.node), data.app);
    }
}
