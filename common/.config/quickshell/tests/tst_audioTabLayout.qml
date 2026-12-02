import QtQuick
import QtTest
import "../components/panels/AudioTabLayout.js" as AudioTabLayout

// How tall a tab of the audio popup grows: its list's own height, or what
// the pinned parts leave of 60% of the screen, where it scrolls.
TestCase {
    name: "AudioTabLayout"

    // A tab grows up to 60% of the screen height, then its list scrolls under
    // what is pinned above it (the tab choice, the level): on a 1080 px
    // screen, 648 px in all.
    function test_aShortListTakesItsOwnHeight() {
        compare(AudioTabLayout.listHeight(200, 1080, 120), 200);
    }

    function test_aLongListScrollsInWhatThePinnedPartsLeave() {
        compare(AudioTabLayout.listHeight(900, 1080, 120), 528);
    }

    function test_whatIsPinnedNeverLeavesLessThanNoList() {
        compare(AudioTabLayout.listHeight(900, 100, 120), 0);
    }

    // Before the popup knows its screen, the list isn't cut.
    function test_withoutAScreenTheListTakesItsOwnHeight() {
        compare(AudioTabLayout.listHeight(900, 0, 120), 900);
    }
}
