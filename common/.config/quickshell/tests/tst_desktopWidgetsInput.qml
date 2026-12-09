import QtQuick
import QtTest
import "../config/DesktopWidgetsModel.js" as DesktopWidgetsModel

// Where the desktop widgets' window takes clicks: only over the interactive
// cards that show, so the rest reaches the desktop.
TestCase {
    name: "DesktopWidgetsInput"

    function card(state) {
        return Object.assign({ interactive: true, active: true, x: 20, y: 30, width: 290, height: 74 }, state);
    }

    function test_onlyAnInteractiveCardThatShowsTakesClicks() {
        compare(DesktopWidgetsModel.inputRegions([
            card(),
            card({ interactive: false, x: 400 }),
            card({ active: false, x: 800 })
        ]), [{ x: 20, y: 30, width: 290, height: 74 }]);
    }

    function test_noCardsTakeNoClicks() {
        compare(DesktopWidgetsModel.inputRegions([]), []);
        compare(DesktopWidgetsModel.inputRegions(undefined), []);
    }

    // A card placed between pixels still takes clicks over all of it.
    function test_theRegionCoversACardAtFractionalPlaces() {
        compare(DesktopWidgetsModel.inputRegions([card({ x: 10.5, y: 20.25, width: 100, height: 50 })]),
            [{ x: 10, y: 20, width: 101, height: 51 }]);
    }
}
