import QtQuick
import QtTest
import "../components/panels" as Panels
import "../config" as Config
import "../config/Motion.js" as Motion

// A tab of the audio popup: the current device's level, its volume or
// "Muted" in grey, then the devices to choose the current one from. Clicking
// the level's icon asks to mute, clicking a device asks to choose it; a long
// list scrolls under the level once the popup would pass 60% of the screen.
TestCase {
    name: "AudioDeviceTab"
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

    function device(nickname, volume, muted) {
        return {
            nickname: nickname,
            description: "",
            name: nickname,
            properties: ({}),
            audio: { volume: volume, muted: muted }
        };
    }

    Component {
        id: tabComponent

        Panels.AudioDeviceTab {
            appearance: barAppearance
            width: 400
            icon: "󰕾"
            mutedIcon: "󰖁"
            noneText: "No audio outputs"
        }
    }

    Component {
        id: signalSpy

        SignalSpy {}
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

    function spy(target, signalName) {
        return createTemporaryObject(signalSpy, this, { target: target, signalName: signalName });
    }

    function test_theLevelShowsTheCurrentDeviceAndItsVolume() {
        const speakers = device("Speakers", 0.4, false);
        const tab = createTemporaryObject(tabComponent, this, { devices: [speakers], current: speakers });

        verify(textOf(tab, "󰕾  Speakers") !== null);
        verify(textOf(tab, "40%") !== null);
    }

    function test_aMutedDeviceReadsMutedInGrey() {
        const speakers = device("Speakers", 0.4, true);
        const tab = createTemporaryObject(tabComponent, this, { devices: [speakers], current: speakers });

        verify(textOf(tab, "󰖁  Speakers") !== null);
        compare(textOf(tab, "Muted").color, theme.textMuted);
    }

    function test_clickingTheLevelsIconAsksToMute() {
        const speakers = device("Speakers", 0.4, false);
        const tab = createTemporaryObject(tabComponent, this, { devices: [speakers], current: speakers });
        const muted = spy(tab, "muteToggled");

        mouseClick(tab, 4, 6);
        compare(muted.count, 1);
    }

    function test_clickingADeviceAsksToChooseIt() {
        const speakers = device("Speakers", 0.4, false);
        const headset = device("G522", 0.7, false);
        const tab = createTemporaryObject(tabComponent, this, {
            devices: [speakers, headset],
            current: speakers
        });
        const chosen = spy(tab, "chosen");

        mouseClick(textOf(tab, "G522"));
        compare(chosen.count, 1);
        compare(chosen.signalArguments[0][0].nickname, "G522");
    }

    function test_withoutDevicesTheListSaysSo() {
        const tab = createTemporaryObject(tabComponent, this, { devices: [], current: null });

        verify(textOf(tab, "No audio outputs") !== null);
    }

    // Twenty rows on a 600 px screen: the tab stays within 60% of it (360 px)
    // with nothing else pinned.
    function test_aLongListScrollsUnderTheLevel() {
        const devices = [];
        for (let i = 0; i < 20; i++)
            devices.push(device("Output " + i, 0.5, false));
        const tab = createTemporaryObject(tabComponent, this, {
            devices: devices,
            current: devices[0],
            screenHeight: 600
        });

        compare(tab.implicitHeight, 360);
    }

    function named(item, name) {
        if (item.objectName === name)
            return item;
        for (let i = 0; i < item.children.length; i++) {
            const found = named(item.children[i], name);
            if (found)
                return found;
        }
        return null;
    }

    // The Input tab's meter, under its level, fills as far as the input's
    // peak reaches.
    function test_theMeterFillsToTheInputsPeak() {
        const mic = device("Mic", 0.6, false);
        const tab = createTemporaryObject(tabComponent, this, {
            devices: [mic],
            current: mic,
            metered: true,
            meterLevel: 0.25
        });
        const meter = named(tab, "meter");

        verify(meter.visible);
        verify(meter.height > 0);
        compare(named(meter, "meterFill").width, meter.width * 0.25);
    }

    // Muted, it sits empty and grey, whatever it last read.
    function test_aMutedInputsMeterIsEmptyAndGrey() {
        const mic = device("Mic", 0.6, true);
        const tab = createTemporaryObject(tabComponent, this, {
            devices: [mic],
            current: mic,
            metered: true,
            meterLevel: 0.8
        });
        const meter = named(tab, "meter");

        compare(named(meter, "meterFill").width, 0);
        compare(meter.color, theme.textMuted);
        verify(meter.opacity < 1);
    }

    // Unmuted, its track is the usual one.
    function test_anUnmutedInputsMeterTrackIsNotGrey() {
        const mic = device("Mic", 0.6, false);
        const tab = createTemporaryObject(tabComponent, this, {
            devices: [mic],
            current: mic,
            metered: true
        });
        const meter = named(tab, "meter");

        compare(meter.color, theme.backgroundSecondary);
        compare(meter.opacity, 1);
    }

    // The Output tab has no meter.
    function test_anUnmeteredTabHasNoMeter() {
        const speakers = device("Speakers", 0.4, false);
        const tab = createTemporaryObject(tabComponent, this, { devices: [speakers], current: speakers });

        verify(!named(tab, "meter").visible);
    }

    // The meter is pinned with the level: a long list still keeps the tab
    // within 60% of the screen.
    function test_aLongListScrollsUnderTheMeter() {
        const devices = [];
        for (let i = 0; i < 20; i++)
            devices.push(device("Input " + i, 0.5, false));
        const tab = createTemporaryObject(tabComponent, this, {
            devices: devices,
            current: devices[0],
            metered: true,
            screenHeight: 600
        });

        compare(tab.implicitHeight, 360);
    }
}
