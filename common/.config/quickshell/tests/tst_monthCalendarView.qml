import QtQuick
import QtTest
import "../config/Motion.js" as Motion
import "../components/panels" as Panels

// The clock popup's month calendar changes month: the ‹ › arrows beside the
// title and the wheel over the grid step one month, and clicking the title
// returns to the current month when another is shown. The view only asks:
// whoever owns the calendar changes its month.
TestCase {
    name: "MonthCalendarView"
    width: 400
    height: 400
    when: windowShown
    visible: true

    QtObject {
        id: fakeAppearance

        property int radius: 12
        property int textSize: 13
        readonly property var motion: Motion.motion(false)
    }

    Component {
        id: viewComponent

        Panels.MonthCalendarView {
            property var asked: []

            width: 320
            appearance: fakeAppearance
            today: new Date(2026, 11, 1)
            onMonthShifted: steps => asked = asked.concat([["shift", steps]])
            onCurrentMonthChosen: asked = asked.concat([["current"]])
        }
    }

    function all(item, predicate, found) {
        found = found || [];
        if (predicate(item))
            found.push(item);
        for (let i = 0; i < item.children.length; i++)
            all(item.children[i], predicate, found);
        return found;
    }

    function button(view, label) {
        return all(view, child => child.label === label && child.activated !== undefined)[0];
    }

    function title(view) {
        return all(view, child => child.objectName === "monthTitle")[0];
    }

    function grid(view) {
        return all(view, child => child instanceof Grid)[0];
    }

    function test_theArrowsAskForTheMonthBeforeAndAfter() {
        const view = createTemporaryObject(viewComponent, this);
        mouseClick(button(view, "‹"));
        mouseClick(button(view, "›"));
        compare(view.asked, [["shift", -1], ["shift", 1]]);
    }

    function test_theWheelOverTheGridStepsAMonthPerNotch() {
        const view = createTemporaryObject(viewComponent, this);
        waitForRendering(view);
        const days = grid(view);
        mouseWheel(days, days.width / 2, days.height / 2, 0, -120);
        mouseWheel(days, days.width / 2, days.height / 2, 0, 120);
        compare(view.asked, [["shift", 1], ["shift", -1]]);
    }

    function test_clickingTheTitleOfAnotherMonthReturnsToTheCurrent() {
        const view = createTemporaryObject(viewComponent, this, { month: { year: 2027, month: 2 } });
        verify(title(view).enabled);
        mouseClick(title(view));
        compare(view.asked, [["current"]]);
    }

    function test_theCurrentMonthsTitleIsNotClickable() {
        const view = createTemporaryObject(viewComponent, this, { month: { year: 2026, month: 11 } });
        verify(!title(view).enabled);
        compare(title(view).cursorShape, Qt.ArrowCursor);
        mouseClick(title(view));
        compare(view.asked, []);
    }
}
