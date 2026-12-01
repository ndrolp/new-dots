import QtQuick
import QtTest
import "../components/panels/PopupPlacement.js" as PopupPlacement

// How wide a popup is: its own width outside a capsule. Inside one, with
// the row at rest, its own width too, never narrower than the capsule; with
// the row expanded again by hovering it while the popup stays open, 40 px
// wider than its own, or as wide as the capsule round that row if that is
// wider. The big panels that open inside the capsule instead of full-screen
// keep their own size.
TestCase {
    name: "CapsulePopupWidth"

    function widthOf(fields) {
        return PopupPlacement.width(Object.assign({
            popup: "audio",
            popupWidth: 440,
            inside: true,
            rowExpanded: false,
            capsuleWidth: 180
        }, fields));
    }

    function test_withTheRowAtRestAPopupInsideKeepsItsOwnWidth() {
        compare(widthOf({}), 440);
    }

    function test_withTheRowAtRestTheClockPopupKeepsItsOwnWidth() {
        compare(widthOf({ popup: "clock", popupWidth: 320 }), 320);
    }

    function test_withTheRowAtRestAPopupIsNeverNarrowerThanTheCapsule() {
        compare(widthOf({ popup: "clock", popupWidth: 320, capsuleWidth: 360 }), 360);
    }

    function test_withTheRowExpandedAPopupInsideGrowsBy40() {
        compare(widthOf({ rowExpanded: true, capsuleWidth: 400 }), 480);
    }

    function test_withTheRowExpandedWiderThanThatThePopupFillsTheCapsule() {
        compare(widthOf({ rowExpanded: true, capsuleWidth: 560 }), 560);
    }

    function test_theCapsuleNotificationCardFollowsTheSameRule() {
        compare(widthOf({ popup: "capsuleNotification", popupWidth: 380 }), 380);
        compare(widthOf({ popup: "capsuleNotification", popupWidth: 380, rowExpanded: true }), 420);
    }

    function test_theBigPanelsKeepTheirOwnSize() {
        const panels = ["launcher", "unifiedSearch", "quickSearch", "wallpapers",
            "colorschemes", "clipboard", "powerMenu", "settings", "audioOutputs"];
        panels.forEach(popup => {
            compare(widthOf({ popup: popup, popupWidth: 640 }), 640, popup);
            compare(widthOf({ popup: popup, popupWidth: 640, rowExpanded: true }), 640, popup);
        });
    }

    function test_outsideACapsuleAPopupKeepsItsOwnWidth() {
        compare(widthOf({ inside: false, popupWidth: 220, rowExpanded: true, capsuleWidth: 600 }), 220);
    }
}
