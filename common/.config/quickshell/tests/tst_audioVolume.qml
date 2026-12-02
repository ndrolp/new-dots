import QtQuick
import QtTest
import "../components/panels/AudioVolume.js" as AudioVolume

// Setting a volume and muting in the audio popup, the same for a device's
// level (one audio) and an app's (all its streams' audio): moving a slider
// sets them all, unmuted; clicking the icon mutes them all, or unmutes them
// once all are muted.
TestCase {
    name: "AudioVolume"

    function audios(levels) {
        return levels.map(level => ({ volume: level[0], muted: level[1] }));
    }

    function test_settingAVolumeSetsEveryAudioUnmuted() {
        const all = audios([[0.3, true], [0.8, false]]);
        AudioVolume.setVolume(all, 0.5);

        compare(all.map(audio => audio.volume), [0.5, 0.5]);
        compare(all.map(audio => audio.muted), [false, false]);
    }

    function test_mutedOnlyOnceAllAre() {
        verify(!AudioVolume.muted(audios([[0.3, true], [0.8, false]])));
        verify(AudioVolume.muted(audios([[0.3, true], [0.8, true]])));
        verify(!AudioVolume.muted([]));
    }

    function test_togglingMutesThemAllThenUnmutesThemAll() {
        const all = audios([[0.3, true], [0.8, false]]);
        AudioVolume.toggleMuted(all);
        compare(all.map(audio => audio.muted), [true, true]);

        AudioVolume.toggleMuted(all);
        compare(all.map(audio => audio.muted), [false, false]);
    }

    // A device's level is one audio: the toggle flips it.
    function test_togglingOneAudioFlipsIt() {
        const one = audios([[0.4, false]]);
        AudioVolume.toggleMuted(one);
        verify(one[0].muted);
        AudioVolume.toggleMuted(one);
        verify(!one[0].muted);
    }
}
