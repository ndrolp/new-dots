import QtQuick
import QtTest
import "../components/panels" as Panels
import "../config/Motion.js" as Motion

// A tabbed popup's body (TabbedPopupBody.qml), as a popup declares it: its
// tabs, the tab asked for and a page per tab. It shows the asked tab's page,
// takes its height and, switching while shown, holds the popup's height
// until the resize is done; opening on a tab it switches at once. A stand-in
// takes the popup's place.
TestCase {
    name: "TabbedPopupBody"
    width: 400
    height: 600
    visible: true
    when: windowShown

    // The popup the body sits in: what it reads of a BarPopup.
    QtObject {
        id: popupFrame

        property var appearance: QtObject {
            property int radius: 12
            property int textSize: 13
            readonly property var motion: Motion.motion(false)
        }
        property bool open: true
        property real reveal: 0
        property bool inside: false
        property real heldHeight: 0
    }

    Component {
        id: bodyComponent

        Panels.TabbedPopupBody {
            property alias small: smallPage
            property alias tall: tallPage

            width: 320
            frame: popupFrame
            tabs: [
                { label: "Small", value: "small" },
                { label: "Tall", value: "tall" }
            ]

            Panels.PopupTabPage {
                id: smallPage

                tab: "small"

                Rectangle {
                    width: parent.width
                    height: 100
                }
            }

            Panels.PopupTabPage {
                id: tallPage

                tab: "tall"

                Rectangle {
                    width: parent.width
                    height: 250
                }
            }
        }
    }

    function init() {
        popupFrame.open = true;
        popupFrame.reveal = 0;
        popupFrame.heldHeight = 0;
    }

    function makeBody(tab) {
        const body = createTemporaryObject(bodyComponent, this, { tab: tab });
        verify(body);
        return body;
    }

    function test_itShowsTheAskedTabsPage() {
        const body = makeBody("tall");

        compare(body.shownTab, "tall");
        verify(body.tall.visible);
        verify(body.tall.shown);
        verify(!body.small.visible);
        verify(!body.small.shown);
    }

    function test_askedForNoTabItShowsTheFirst() {
        const body = makeBody("");

        compare(body.shownTab, "small");
        verify(body.small.visible);
        verify(!body.tall.visible);
    }

    // It is as tall as its segmented choice (32), its spacing (10) and the
    // shown page.
    function test_itTakesTheShownPagesHeight() {
        const body = makeBody("small");
        tryCompare(body, "height", 142);

        body.tab = "tall";
        tryCompare(body, "height", 292);
        compare(popupFrame.heldHeight, 0);
    }

    // Shown, a switch crossfades: the popup holds the taller height while
    // it resizes, then lets go at the new page's.
    function test_switchingWhileShownHoldsThePopupUntilItHasResized() {
        const body = makeBody("tall");
        tryCompare(body, "height", 292);
        popupFrame.reveal = 1;

        body.tab = "small";
        // The new page shows a frame after the switch, once the old is captured.
        tryCompare(popupFrame, "heldHeight", 292);
        verify(body.tall.visible);
        tryCompare(popupFrame, "heldHeight", 0, 2000);
        tryCompare(body, "height", 142);
        verify(body.small.visible);
        tryCompare(body.tall, "visible", false);
    }
}
