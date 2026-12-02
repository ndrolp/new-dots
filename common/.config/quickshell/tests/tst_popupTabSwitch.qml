import QtQuick
import QtTest
import "../config/Motion.js" as Motion
import "../components/panels/PopupTabSwitch.js" as PopupTabSwitch
import "../components/bar/CapsuleMotion.js" as CapsuleMotion

// Switching tabs in a tabbed popup (the clock popup's, TabbedPopupBody.qml):
// it shows the tab asked for, the outgoing tab fades out while the popup
// resizes, the incoming one fades in a third of the way through, and nothing
// moves under Reduce motion or while it opens.
TestCase {
    name: "PopupTabSwitch"

    readonly property var motion: Motion.motion(false)
    readonly property var tabs: [
        { label: "Calendar", value: "calendar" },
        { label: "Pomodoro", value: "pomodoro" }
    ]

    // The popup shows the tab asked for when it has one by that name, and
    // its first tab otherwise (nothing asked yet, or a tab it doesn't have).
    function test_itShowsTheTabAskedForOrItsFirst_data() {
        return [
            { tag: "first", asked: "calendar", shown: "calendar" },
            { tag: "second", asked: "pomodoro", shown: "pomodoro" },
            { tag: "nothing asked", asked: "", shown: "calendar" },
            { tag: "unknown", asked: "volume", shown: "calendar" }
        ];
    }

    function test_itShowsTheTabAskedForOrItsFirst(data) {
        compare(PopupTabSwitch.shownTab(data.asked, tabs), data.shown);
    }

    // Without tabs it shows none.
    function test_withoutTabsItShowsNone() {
        compare(PopupTabSwitch.shownTab("calendar", []), "");
    }
    readonly property var crossfade: ({
        contentsOpacity: 0.4, contentsScale: 0.97,
        outgoingOpacity: 0.2, outgoingScale: 0.96
    })

    // The tab switched to takes the incoming look, the one switched from the
    // outgoing look, and any other tab isn't shown.
    function test_eachTabTakesItsPartInTheCrossfade_data() {
        return [
            { tag: "incoming", tab: "pomodoro", look: { visible: true, opacity: 0.4, scale: 0.97 } },
            { tag: "outgoing", tab: "calendar", look: { visible: true, opacity: 0.2, scale: 0.96 } },
            { tag: "neither", tab: "other", look: { visible: false, opacity: 0, scale: 1 } }
        ];
    }

    function test_eachTabTakesItsPartInTheCrossfade(data) {
        compare(PopupTabSwitch.tabLook(data.tab, "pomodoro", "calendar", crossfade), data.look);
    }

    // Inside a capsule the tabs crossfade as the capsule's contents do: the
    // new one waits a third of its expanding spring (117 ms). Attached or
    // floating, a third of the popup's own resize (220 ms): 73 ms. Either
    // way the old one fades out over 110 ms and the new one in over 200.
    function test_theNewTabWaitsAThirdOfTheResize_data() {
        return [
            { tag: "inside", inside: true, delay: 117, length: 317 },
            { tag: "attached or floating", inside: false, delay: 73, length: 273 }
        ];
    }

    function test_theNewTabWaitsAThirdOfTheResize(data) {
        const timing = PopupTabSwitch.crossfadeMotion(motion, data.inside, true);
        compare(timing.capsule.contentsDelay, data.delay);
        compare(timing.capsule.contentsOut, 110);
        compare(timing.capsule.contentsIn, 200);
        compare(timing.capsule.contentsScale, 0.95);
        compare(CapsuleMotion.contentsLength(timing), data.length);
    }

    // Opening on a tab, or under Reduce motion, the tab switches at once.
    function test_switchingAtOnce_data() {
        return [
            { tag: "opening", motion: Motion.motion(false), animates: true, inside: false, opening: true },
            { tag: "opening inside", motion: Motion.motion(false), animates: true, inside: true, opening: true },
            { tag: "reduce motion", motion: Motion.motion(true), inside: false, opening: false },
            { tag: "reduce motion inside", motion: Motion.motion(true), inside: true, opening: false }
        ];
    }

    function test_switchingAtOnce(data) {
        const timing = PopupTabSwitch.crossfadeMotion(data.motion, data.inside, !data.opening);
        compare(CapsuleMotion.contentsLength(timing), 0);
    }

    // Inside a capsule the popup resizes on the capsule's spring, so the
    // capsule round it moves as it always does: growing overshoots slightly
    // and settles in 350 ms, shrinking takes 280 ms without bounce. Attached
    // or floating, it resizes as the shell's sizes do: 220 ms, easing out.
    function test_thePopupResizesToTheNewTab_data() {
        return [
            { tag: "growing inside", inside: true, from: 200, to: 300,
                resize: { duration: 350, easing: Easing.OutBack, overshoot: 0.9 } },
            { tag: "shrinking inside", inside: true, from: 300, to: 200,
                resize: { duration: 280, easing: Easing.OutCubic, overshoot: 0 } },
            { tag: "growing outside", inside: false, from: 200, to: 300,
                resize: { duration: 220, easing: Easing.OutCubic, overshoot: 0 } },
            { tag: "shrinking outside", inside: false, from: 300, to: 200,
                resize: { duration: 220, easing: Easing.OutCubic, overshoot: 0 } }
        ];
    }

    function test_thePopupResizesToTheNewTab(data) {
        compare(PopupTabSwitch.resize(motion, data.inside, data.from, data.to), data.resize);
    }

    // Under Reduce motion it takes the new tab's size at once.
    function test_underReduceMotionItResizesAtOnce() {
        const reduced = Motion.motion(true);
        compare(PopupTabSwitch.resize(reduced, true, 200, 300).duration, 0);
        compare(PopupTabSwitch.resize(reduced, false, 200, 300).duration, 0);
    }

    // At rest only the shown tab shows, fully.
    function test_atRestOnlyTheShownTabShows() {
        const rest = { contentsOpacity: 1, contentsScale: 1, outgoingOpacity: 0, outgoingScale: 1 };
        compare(PopupTabSwitch.tabLook("calendar", "calendar", null, rest),
            { visible: true, opacity: 1, scale: 1 });
        compare(PopupTabSwitch.tabLook("pomodoro", "calendar", null, rest).visible, false);
    }
}
