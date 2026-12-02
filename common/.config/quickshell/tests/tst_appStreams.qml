import QtQuick
import QtTest
import "../components/panels/AppStreams.js" as AppStreams

// The app streams the audio popup lists under its devices: the apps playing
// on an audio output and the apps recording from an audio input, one per
// app however many streams it opens, only while linked and playing, and
// never what the shell itself reads.
TestCase {
    name: "AppStreams"

    function node(id, mediaClass, properties) {
        return {
            id: id,
            isStream: mediaClass.indexOf("Stream/") === 0,
            properties: Object.assign({ "media.class": mediaClass }, properties || {})
        };
    }

    // As pw-dump showed them: Chrome playing through pipewire-pulse, cava
    // capturing the headset's output.
    function chrome(id) {
        return node(id, "Stream/Output/Audio", {
            "node.name": "Google Chrome",
            "application.name": "Google Chrome",
            "application.icon-name": "google-chrome",
            "application.process.binary": "chrome"
        });
    }

    function link(source, target, active) {
        return { source: source, target: target, active: active !== false };
    }

    function names(apps) {
        return apps.map(app => app.name);
    }

    function test_anAppPlayingOnAnOutputIsListedWithItsIcon() {
        const apps = AppStreams.playing([node(46, "Audio/Sink"), chrome(106)], [link(106, 46)]);

        compare(names(apps), ["Google Chrome"]);
        compare(apps[0].icon, "google-chrome");
    }

    // mpv names its icon on its stream (media.icon-name), not as the app's.
    function test_anAppsIconCanBeItsStreams() {
        const mpv = node(108, "Stream/Output/Audio", {
            "application.name": "mpv",
            "application.process.binary": "mpv-bin",
            "media.icon-name": "mpv"
        });
        compare(AppStreams.playing([node(46, "Audio/Sink"), mpv], [link(108, 46)])[0].icon, "mpv");
    }

    // Without any icon name, its binary's is looked up instead.
    function test_anAppWithoutAnIconNameUsesItsBinarys() {
        const mpv = node(108, "Stream/Output/Audio", {
            "application.name": "mpv",
            "application.process.binary": "mpv"
        });
        compare(AppStreams.playing([node(46, "Audio/Sink"), mpv], [link(108, 46)])[0].icon, "mpv");
    }

    // Paused, a player keeps its stream linked, but the links stop being
    // active (pw-dump: mpv paused, its links "paused", pulse.corked true).
    function test_aPausedAppIsNotListed() {
        compare(AppStreams.playing([node(46, "Audio/Sink"), chrome(106)], [link(106, 46, false)]), []);
    }

    // Chrome opens a stream per tab, all named alike; on two outputs, or
    // linked twice, still one app with each stream once.
    function test_anAppsStreamsAreOneApp() {
        const apps = AppStreams.playing(
            [node(46, "Audio/Sink"), node(63, "Audio/Sink"), chrome(106), chrome(107)],
            [link(106, 46), link(107, 63), link(106, 63)]);

        compare(names(apps), ["Google Chrome"]);
        compare(apps[0].streams.map(stream => stream.id), [106, 107]);
    }

    // Grouped by binary, then name: two players of one name are two apps.
    function test_differentBinariesAreDifferentApps() {
        const mpv = node(108, "Stream/Output/Audio", {
            "application.name": "Google Chrome",
            "application.process.binary": "mpv"
        });
        const apps = AppStreams.playing([node(46, "Audio/Sink"), chrome(106), mpv],
            [link(106, 46), link(108, 46)]);

        compare(apps.length, 2);
    }

    function cava() {
        return node(119, "Stream/Input/Audio", {
            "node.name": "cava",
            "stream.capture.sink": "true",
            "media.category": "Capture"
        });
    }

    // What plays is a stream linked into an output: not the output's own
    // links out to what captures it, nor an app linked to another app.
    function test_onlyAStreamIntoAnOutputPlays() {
        const recorder = node(130, "Stream/Input/Audio", { "application.name": "OBS" });
        compare(AppStreams.playing([node(46, "Audio/Sink"), chrome(106), cava(), recorder],
            [link(46, 119), link(106, 130)]), []);
    }

    function discord(id) {
        return node(id, "Stream/Input/Audio", {
            "application.name": "Discord",
            "application.process.binary": "Discord"
        });
    }

    // An app recording from a microphone, or from a noise filter's virtual
    // input.
    function test_anAppRecordingFromAnInputIsListed() {
        const apps = AppStreams.recording(
            [node(37, "Audio/Source"), node(68, "Audio/Source/Virtual"), discord(140), discord(141)],
            [link(37, 140), link(68, 141)]);

        compare(names(apps), ["Discord"]);
        compare(apps[0].streams.length, 2);
    }

    // The input meter's peak monitor, as Quickshell names its stream.
    function peakMonitor() {
        return node(150, "Stream/Input/Audio", {
            "node.name": "quickshell-peak-monitor",
            "media.category": "Monitor",
            "application.name": "Quickshell Peak Detect"
        });
    }

    // Neither cava capturing the output, nor the input meter, nor anything
    // the shell itself plays or records.
    function test_theShellsOwnStreamsAreNeverListed() {
        const shell = { "application.process.binary": "quickshell" };
        const nodes = [node(46, "Audio/Sink"), node(37, "Audio/Source"), cava(), peakMonitor(),
            node(160, "Stream/Output/Audio", shell), node(161, "Stream/Input/Audio", shell)];
        const links = [link(46, 119), link(37, 150), link(160, 46), link(37, 161)];

        compare(AppStreams.playing(nodes, links), []);
        compare(AppStreams.recording(nodes, links), []);
    }

    // The peak monitor without its stream.monitor flag is still the shell's.
    function test_thePeakMonitorIsKnownByItsName() {
        const monitor = node(150, "Stream/Input/Audio", { "node.name": "quickshell-peak-monitor" });
        compare(AppStreams.recording([node(37, "Audio/Source"), monitor], [link(37, 150)]), []);
    }

    function app(levels) {
        return {
            name: "Google Chrome",
            icon: "google-chrome",
            streams: levels.map(level => ({ audio: { volume: level[0], muted: level[1] } }))
        };
    }

    // An app's volume is its loudest stream's, unmuted ones first.
    function test_anAppsVolumeIsItsLoudestStreams() {
        compare(AppStreams.volume(app([[0.3, false], [0.8, false]])), 0.8);
        compare(AppStreams.volume(app([[0.3, false], [0.8, true]])), 0.3);
    }

    // Muted only once all its streams are; it plays while any one does.
    function test_anAppIsMutedOnlyWithAllItsStreams() {
        verify(!AppStreams.muted(app([[0.3, true], [0.8, false]])));
        verify(AppStreams.muted(app([[0.3, true], [0.8, true]])));
    }

    function test_movingAnAppsSliderSetsEveryStreamUnmuted() {
        const chromeApp = app([[0.3, true], [0.8, false]]);
        AppStreams.setVolume(chromeApp, 0.5);

        compare(chromeApp.streams.map(stream => stream.audio.volume), [0.5, 0.5]);
        compare(chromeApp.streams.map(stream => stream.audio.muted), [false, false]);
    }

    function test_mutingAnAppMutesEveryStreamAndUnmutingUnmutesThem() {
        const chromeApp = app([[0.3, true], [0.8, false]]);
        AppStreams.toggleMuted(chromeApp);
        compare(chromeApp.streams.map(stream => stream.audio.muted), [true, true]);

        AppStreams.toggleMuted(chromeApp);
        compare(chromeApp.streams.map(stream => stream.audio.muted), [false, false]);
    }

    // A stream not bound yet has no audio: it is left out until it is.
    function test_aStreamWithoutAudioIsSkipped() {
        const chromeApp = app([[0.3, false]]);
        chromeApp.streams.push({ audio: null });
        compare(AppStreams.volume(chromeApp), 0.3);
        AppStreams.setVolume(chromeApp, 0.6);
        compare(chromeApp.streams[0].audio.volume, 0.6);
    }
}
