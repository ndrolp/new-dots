import QtQuick
import QtTest
import "../components/panels/InputMeter.js" as InputMeter

// The audio popup's Input tab meter reads the audio input only while it can
// be seen and there is something to read.
TestCase {
    name: "InputMeter"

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
        compare(InputMeter.listens(data.shown, data.open, data.input), data.listens);
    }
}
