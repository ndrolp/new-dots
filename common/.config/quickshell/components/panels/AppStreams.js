.pragma library
.import "../AudioNodes.js" as AudioNodes
.import "../bar/PrivacyIndicator.js" as PrivacyIndicator
.import "AudioVolume.js" as AudioVolume

// The app streams the audio popup lists under its devices: pure logic, no
// Quickshell. `nodes` are PipeWire nodes (Quickshell PwNodes, bound, or
// anything with the same `id`, `isStream` and `properties`), `links` are
// `{ source, target, active }`, node ids and whether the link is active.
// Each app is `{ name, icon, streams }`, `icon` an icon name or "" and
// `streams` its nodes, in the order their links come.

// The apps playing on an audio output: their streams linked into one.
function playing(nodes, links) {
    return apps(nodes, links, link => ({ stream: link.source, device: link.target }), AudioNodes.isOutput);
}

// The apps recording from an audio input: their streams linked out of one,
// a noise filter's virtual input too.
function recording(nodes, links) {
    return apps(nodes, links, link => ({ stream: link.target, device: link.source }), AudioNodes.isInput);
}

// The apps whose own streams (AudioNodes.isAppStream, so never what the
// shell reads) have an active link with a device `isDevice` takes, `ends`
// telling a link's stream from its device. A paused player keeps its stream
// linked, its links no longer active.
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
        if (!link.active || !stream || !device || !AudioNodes.isAppStream(stream) || !isDevice(device))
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
// until it is): what its slider and its icon set (AudioVolume.js).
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
    return AudioVolume.muted(audios(app));
}
