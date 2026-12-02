.pragma library
.import "../bar/PrivacyIndicator.js" as PrivacyIndicator

// The app streams the audio popup lists under its devices: pure logic, no
// Quickshell. `nodes` are PipeWire nodes (Quickshell PwNodes, bound, or
// anything with the same `id`, `isStream` and `properties`), `links` are
// `{ source, target, active }`, node ids and whether the link is active.
// Each app is `{ name, icon, streams }`, `icon` an icon name or "" and
// `streams` its nodes, in the order their links come.

// The apps playing on an audio output: their streams linked into one.
function playing(nodes, links) {
    return apps(nodes, links, link => ({ stream: link.source, device: link.target }), isOutput);
}

// The apps recording from an audio input: their streams linked out of one,
// a noise filter's virtual input too.
function recording(nodes, links) {
    return apps(nodes, links, link => ({ stream: link.target, device: link.source }),
        node => PrivacyIndicator.deviceKind(node) === "microphone");
}

// The apps whose streams have an active link with a device `isDevice`
// takes, `ends` telling a link's stream from its device. A paused player
// keeps its stream linked, its links no longer active.
function apps(nodes, links, ends, isDevice) {
    const byId = {};
    (nodes || []).forEach(node => {
        if (node)
            byId[node.id] = node;
    });

    const found = [];
    const byKey = {};
    (links || []).forEach(link => {
        const pair = ends(link);
        const stream = byId[pair.stream];
        const device = byId[pair.device];
        if (!link.active || !stream || !device || !isAppStream(stream) || !isDevice(device))
            return;

        const key = appKey(stream);
        if (!byKey[key]) {
            byKey[key] = {
                name: PrivacyIndicator.appName(stream),
                icon: appIcon(stream),
                streams: []
            };
            found.push(byKey[key]);
        }
        if (byKey[key].streams.indexOf(stream) === -1)
            byKey[key].streams.push(stream);
    });
    return found;
}

// The node name of the stream Quickshell's peak monitor (the input meter)
// opens.
const peakMonitorName = "quickshell-peak-monitor";

// An app's own stream, not one the shell reads: what the privacy indicator
// counts as recording (no cava, no level meter, no filter chain's half,
// nothing the shell runs), and never the input meter, flagged or not.
function isAppStream(node) {
    return PrivacyIndicator.isRecording(node)
        && (node.properties || {})["node.name"] !== peakMonitorName;
}

// An audio output: a sink that is a device (a virtual one too), not a
// stream.
function isOutput(node) {
    const mediaClass = String((node.properties || {})["media.class"] || "");
    return !node.isStream && mediaClass.startsWith("Audio/Sink");
}

// What makes streams one app's: its binary, else its name, else the
// stream's.
function appKey(node) {
    const properties = node.properties || {};
    return properties["application.process.binary"] || properties["application.name"]
        || properties["node.name"] || "";
}

// An app's icon name: the one it gives, else its stream's (mpv names it
// there), else its binary's.
function appIcon(node) {
    const properties = node.properties || {};
    return properties["application.icon-name"] || properties["media.icon-name"]
        || properties["application.process.binary"] || "";
}

// The audio of an app's streams that are bound (a PwNode's `audio` is null
// until it is).
function audios(app) {
    return ((app || {}).streams || []).map(stream => stream && stream.audio).filter(audio => !!audio);
}

// An app's volume: its loudest unmuted stream's, else its loudest's; 0
// without any.
function volume(app) {
    const all = audios(app);
    const playing = all.filter(audio => !audio.muted);
    return Math.max(0, ...(playing.length > 0 ? playing : all).map(audio => audio.volume));
}

// Whether an app is muted: all its streams are (and it has one).
function muted(app) {
    const all = audios(app);
    return all.length > 0 && all.every(audio => audio.muted);
}

// Sets every stream of an app to `level`, unmuted, as its slider moved.
function setVolume(app, level) {
    audios(app).forEach(audio => {
        audio.muted = false;
        audio.volume = level;
    });
}

// Mutes every stream of an app, or unmutes them all if it was muted.
function toggleMuted(app) {
    const mute = !muted(app);
    audios(app).forEach(audio => audio.muted = mute);
}
