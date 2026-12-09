import QtQuick
import QtTest
import "../config/DesktopWidgetsModel.js" as DesktopWidgetsModel

// The desktop widgets that share a position stack away from its edge in the
// monitor's stack order, 10px apart; a hidden one takes no place.
TestCase {
    name: "DesktopWidgetsStack"

    readonly property var order: ["media", "system", "calendar", "network", "weather", "cava"]

    function card(widget, position, height, shown) {
        return { widget: widget, position: position, height: height, shown: shown === undefined ? true : shown };
    }

    function test_aWidgetAloneStartsAtItsEdge() {
        const cards = [card("system", "top-right", 96)];

        compare(DesktopWidgetsModel.stackPlace(order, cards, "system"), { offset: 0, height: 96 });
    }

    function test_aWidgetStacksAfterThoseBeforeItInTheOrder() {
        const cards = [card("calendar", "top-left", 74), card("media", "top-left", 74),
            card("weather", "top-left", 62)];

        compare(DesktopWidgetsModel.stackPlace(order, cards, "media"), { offset: 0, height: 230 });
        compare(DesktopWidgetsModel.stackPlace(order, cards, "calendar"), { offset: 84, height: 230 });
        compare(DesktopWidgetsModel.stackPlace(order, cards, "weather"), { offset: 168, height: 230 });
    }

    function test_widgetsAtOtherPositionsDontCount() {
        const cards = [card("media", "bottom-left", 74), card("system", "top-right", 96),
            card("network", "bottom-left", 116)];

        compare(DesktopWidgetsModel.stackPlace(order, cards, "network"), { offset: 84, height: 200 });
        compare(DesktopWidgetsModel.stackPlace(order, cards, "system"), { offset: 0, height: 96 });
    }

    function test_aHiddenWidgetTakesNoPlace() {
        const cards = [card("media", "bottom-left", 74, false), card("network", "bottom-left", 116)];

        compare(DesktopWidgetsModel.stackPlace(order, cards, "network"), { offset: 0, height: 116 });
    }

    function test_theStackFollowsTheMonitorsOrder() {
        const cards = [card("media", "top-left", 74), card("calendar", "top-left", 74)];

        compare(DesktopWidgetsModel.stackPlace(["calendar", "media"], cards, "media"), { offset: 84, height: 158 });
    }
}
