import QtQuick
import QtTest
import "../components/bar" as Bar
import "../config/BarProfileModel.js" as BarProfileModel

// The bar's workspaces element in its two styles, both moving as GNOME's
// indicator does. Numbers: a button per workspace, with an accent highlight
// that slides to the focused one. GNOME: a dot per workspace, the focused one
// four dots long, with no numbers or app counts; a click on a dot still
// switches to its workspace.
TestCase {
    name: "WorkspaceStyles"
    width: 400
    height: 400
    visible: true
    when: windowShown

    QtObject {
        id: profile

        property string barPosition: "top"
        property int barHeight: 40
        property int spacing: 4
        property int radius: 8
        property int workspaceButtonSize: 20
        property int textSize: 14
        property int activeWorkspaceHorizontalPadding: 6
        property bool pillsTransparent: false
        property string barStyle: "opaque"
        property bool elementBorder: false
        property var barElements: elements("gnome")
        property var motion: ({ short: 0, medium: 0, long: 0, brief: 0, easing: 0,
            capsule: { expand: { duration: 0, easing: 0, overshoot: 0 } } })
    }

    // Workspaces 1 to 3, 2 shown and 1 with windows.
    QtObject {
        id: fakeService

        property var switchedTo: []
        property int focused: 2

        function workspacesForScreen() {
            return [1, 2, 3];
        }

        function monitorDescriptionForScreen() {
            return "monitor";
        }

        function isActive(workspaceId) {
            return workspaceId === focused;
        }

        function isOccupied(workspaceId) {
            return workspaceId <= 2;
        }

        function isUrgent() {
            return false;
        }

        function toplevelCount() {
            return 1;
        }

        function switchTo(workspaceId) {
            switchedTo = switchedTo.concat([workspaceId]);
        }
    }

    Component {
        id: workspaces

        Bar.Workspaces {
            appearance: profile
            monitorScreen: "screen"
            monitors: ({ workspacesFor: () => 3 })
            workspaceService: fakeService
        }
    }

    function elements(style) {
        return BarProfileModel.normalizeBarElements({
            left: [{ id: "workspaces", enabled: true,
                options: { style: style, appCountVisible: true } }],
            center: [], right: []
        });
    }

    function init() {
        profile.barPosition = "top";
        profile.barElements = elements("gnome");
        fakeService.switchedTo = [];
        fakeService.focused = 2;
    }

    function shown() {
        const element = createTemporaryObject(workspaces, this);
        waitForRendering(element);
        return element;
    }

    function buttons(element) {
        const stack = element.children[0];
        const found = [];
        for (let index = 0; index < stack.children.length; index++) {
            if (stack.children[index].workspaceId)
                found.push(stack.children[index]);
        }
        return found;
    }

    // What a button draws: its dot, and whether its number and app count show.
    function drawn(button) {
        const dot = button.children[0];
        const label = button.children[1];
        const count = button.children[2];
        return { dot: dot.visible ? [dot.width, dot.height] : null,
            label: label.visible, count: count.visible };
    }

    function test_theStyleIsNumbersUnlessDotsAreChosen() {
        compare(BarProfileModel.elementOptions(elements(undefined), "workspaces").style, "numbers");
        compare(BarProfileModel.elementOptions(elements("gnome"), "workspaces").style, "gnome");
        compare(BarProfileModel.elementOptions(elements("stars"), "workspaces").style, "numbers");
        compare(BarProfileModel.elementOptionField("workspaces", "style").choices,
            [{ label: "Numbers", value: "numbers" }, { label: "GNOME", value: "gnome" }]);
    }

    function test_theShownWorkspacesDotIsFourDotsLong() {
        // A dot is half the text size: 7.
        const [first, second, third] = buttons(shown());

        compare(drawn(first), { dot: [7, 7], label: false, count: false });
        compare(drawn(second), { dot: [28, 7], label: false, count: false });
        compare(drawn(third), { dot: [7, 7], label: false, count: false });
    }

    function test_onASideBarTheDotsRunDownIt() {
        profile.barPosition = "left";
        const [first, second] = buttons(shown());

        compare(drawn(first).dot, [7, 7]);
        compare(drawn(second).dot, [7, 28]);
        verify(second.y > first.y);
    }

    function test_theNumbersStyleDrawsNoDots() {
        profile.barElements = elements("numbers");
        const [first, second] = buttons(shown());

        compare(drawn(first), { dot: null, label: true, count: true });
        compare(drawn(second).dot, null);
    }

    function test_aClickOnADotSwitchesToItsWorkspace() {
        const third = buttons(shown())[2];

        mouseClick(third, third.width / 2, third.height / 2);
        compare(fakeService.switchedTo, [3]);
    }

    function highlightOf(element) {
        return element.children.find(child => child.z === -1);
    }

    function test_theNumbersHighlightSlidesToTheFocusedButton() {
        profile.barElements = elements("numbers");
        const element = shown();
        const highlight = highlightOf(element);
        const [first, second, third] = buttons(element);

        // Buttons 20 long, the focused one 32, 4 apart.
        compare([highlight.x - element.children[0].x, highlight.width], [24, 32]);
        compare(highlight.opacity, 1);
        verify(Qt.colorEqual(second.color, "transparent"));

        fakeService.focused = 3;
        compare([highlight.x - element.children[0].x, highlight.width], [48, 32]);
        compare([first.width, second.width, third.width], [20, 20, 32]);
    }

    // Focus on another monitor: it fades where it was.
    function test_theNumbersHighlightFadesWithNoWorkspaceFocusedHere() {
        profile.barElements = elements("numbers");
        const element = shown();
        const highlight = highlightOf(element);

        fakeService.focused = 7;
        compare(highlight.opacity, 0);
        compare(highlight.x - element.children[0].x, 24);
    }

    function test_theGnomeStyleHasNoHighlight() {
        verify(!highlightOf(shown()).visible);
    }
}
