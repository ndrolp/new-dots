import QtQuick
import QtTest
import "../components/panels/PopupPlacement.js" as PopupPlacement

// How wide a popup is: its own width outside a capsule; inside one, the
// width of the capsule's expanded row, never under 320 px, so the capsule
// keeps one width and only grows downward. The big panels that open inside
// the capsule instead of full-screen keep their own size.
TestCase {
    name: "CapsulePopupWidth"

    function widthOf(fields) {
        return PopupPlacement.width(Object.assign({
            popup: "audio",
            popupWidth: 440,
            inside: true,
            expandedRowWidth: 520,
            restingRowWidth: 180
        }, fields));
    }

    function test_aPopupInsideACapsuleIsAsWideAsItsExpandedRow() {
        compare(widthOf({}), 520);
    }

    function test_aPopupWiderThanTheExpandedRowNarrowsToIt() {
        compare(widthOf({ popupWidth: 600 }), 520);
    }

    function test_aPopupInsideNeverGoesUnder320() {
        compare(widthOf({ popupWidth: 220, expandedRowWidth: 250 }), 320);
    }

    function test_theCapsuleNotificationCardTakesTheRowWidthToo() {
        compare(widthOf({ popup: "capsuleNotification", popupWidth: 380 }), 520);
    }

    function test_theClockPopupTakesTheRowWidth() {
        compare(widthOf({ popup: "clock", popupWidth: 320 }), 520);
    }

    function test_theBigPanelsKeepTheirOwnSize() {
        const panels = ["launcher", "unifiedSearch", "quickSearch", "wallpapers",
            "colorschemes", "clipboard", "powerMenu", "settings", "audioOutputs"];
        panels.forEach(popup => compare(widthOf({ popup: popup, popupWidth: 640 }), 640, popup));
    }

    function test_withoutAnExpandedRowSeenYetItTakesTheRowAtRest() {
        compare(widthOf({ expandedRowWidth: 0, restingRowWidth: 400 }), 400);
    }

    function test_withoutAnExpandedRowSeenYetTheFloorStillHolds() {
        compare(widthOf({ expandedRowWidth: 0, restingRowWidth: 180 }), 320);
    }

    function test_outsideACapsuleAPopupKeepsItsOwnWidth() {
        compare(widthOf({ inside: false, popupWidth: 220 }), 220);
    }
}
