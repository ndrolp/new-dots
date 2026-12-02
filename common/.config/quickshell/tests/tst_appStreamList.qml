import QtQuick
import QtTest
import "../components/panels" as Panels
import "../config" as Config
import "../config/Motion.js" as Motion

// The app streams under a tab's devices in the audio popup: a row per app,
// its name and its volume or "Muted" in grey; clicking its icon mutes all
// its streams. Without any, the tab says so.
TestCase {
    name: "AppStreamList"
    width: 500
    height: 500
    // Clicks reach only what is shown.
    visible: true
    when: windowShown

    Config.Theme {
        id: theme
    }

    QtObject {
        id: barAppearance

        property int radius: 12
        property int textSize: 13
        readonly property var motion: Motion.motion(true)
    }

    Component {
        id: listComponent

        Panels.AppStreamList {
            appearance: barAppearance
            width: 400
            emptyText: "No apps playing"
        }
    }

    // A stream's audio, an object as Quickshell's PwNodeAudio is.
    Component {
        id: streamAudio

        QtObject {
            property real volume
            property bool muted
        }
    }

    // An app of two streams at `volume`.
    function app(name, volume, muted) {
        const stream = () => ({
            audio: createTemporaryObject(streamAudio, this, { volume: volume, muted: muted })
        });
        return { name: name, icon: "", streams: [stream(), stream()] };
    }

    function textOf(item, text) {
        if (item.text === text)
            return item;
        for (let i = 0; i < item.children.length; i++) {
            const found = textOf(item.children[i], text);
            if (found)
                return found;
        }
        return null;
    }

    function test_anAppShowsItsNameAndVolume() {
        const list = createTemporaryObject(listComponent, this, { apps: [app("Google Chrome", 0.4, false)] });

        verify(textOf(list, "Google Chrome") !== null);
        verify(textOf(list, "40%") !== null);
        verify(textOf(list, "No apps playing") === null || !textOf(list, "No apps playing").visible);
    }

    function test_aMutedAppReadsMutedInGrey() {
        const list = createTemporaryObject(listComponent, this, { apps: [app("Google Chrome", 0.4, true)] });

        compare(textOf(list, "Muted").color, theme.textMuted);
    }

    function test_clickingAnAppsIconMutesAllItsStreams() {
        const chrome = app("Google Chrome", 0.4, false);
        const list = createTemporaryObject(listComponent, this, { apps: [chrome] });
        waitForRendering(list);

        mouseClick(list, 10, 10);
        compare(chrome.streams.map(stream => stream.audio.muted), [true, true]);
        verify(textOf(list, "Muted") !== null);
    }

    function test_withoutAppsTheListSaysSo() {
        const list = createTemporaryObject(listComponent, this, { apps: [] });

        verify(textOf(list, "No apps playing").visible);
    }
}
