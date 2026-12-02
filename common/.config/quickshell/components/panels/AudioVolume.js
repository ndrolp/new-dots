.pragma library

// Setting a volume and muting in the audio popup, the same for a device's
// level and an app's: pure logic, no Quickshell. `audios` are PwNodeAudio
// objects (a device's one, an app's streams'), or anything with the same
// `volume` and `muted` fields.

// Whether they are muted: all of them are (and there is one).
function muted(audios) {
    return audios.length > 0 && audios.every(audio => audio.muted);
}

// Sets every one to `volume`, unmuted, as a slider moved.
function setVolume(audios, volume) {
    audios.forEach(audio => {
        audio.muted = false;
        audio.volume = volume;
    });
}

// Mutes every one, or unmutes them all if all were muted.
function toggleMuted(audios) {
    const mute = !muted(audios);
    audios.forEach(audio => audio.muted = mute);
}
