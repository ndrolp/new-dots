import QtQuick
import QtTest
import "../components/bar"

// When hovering the capsule expands it: after a short hover, and it stays
// expanded a while after the pointer leaves. A popup opening inside it folds
// it at once, and hovering expands it again only after the pointer has left.
TestCase {
    name: "CapsuleHover"

    Component {
        id: hoverComponent

        CapsuleHover {}
    }

    function hover() {
        return createTemporaryObject(hoverComponent, this);
    }

    function test_itStartsCollapsed() {
        compare(hover().expanded, false);
    }

    // Hovering it for about 150 ms expands it.
    function test_hoveringExpandsAfterAMoment() {
        const capsule = hover();

        capsule.hovering = true;
        wait(80);
        compare(capsule.expanded, false);
        tryCompare(capsule, "expanded", true, 300);
    }

    // A quick pass over it doesn't expand it.
    function test_aQuickPassDoesNotExpand() {
        const capsule = hover();

        capsule.hovering = true;
        wait(60);
        capsule.hovering = false;
        wait(250);
        compare(capsule.expanded, false);
    }

    // Leaving it collapses it about 400 ms later.
    function test_leavingCollapsesAfterAWhile() {
        const capsule = hover();
        capsule.hovering = true;
        tryCompare(capsule, "expanded", true, 300);

        capsule.hovering = false;
        wait(250);
        compare(capsule.expanded, true);
        tryCompare(capsule, "expanded", false, 400);
    }

    // Coming back before then keeps it expanded.
    function test_comingBackKeepsItExpanded() {
        const capsule = hover();
        capsule.hovering = true;
        tryCompare(capsule, "expanded", true, 300);

        capsule.hovering = false;
        wait(200);
        capsule.hovering = true;
        wait(400);
        compare(capsule.expanded, true);
    }

    // A popup opening inside it folds it at once, though the pointer is still
    // over it.
    function test_foldingCollapsesAtOnce() {
        const capsule = hover();
        capsule.hovering = true;
        tryCompare(capsule, "expanded", true, 300);

        capsule.fold();
        compare(capsule.expanded, false);
    }

    // The pointer still resting on it doesn't expand it again.
    function test_thePointerStillOnItDoesNotExpandIt() {
        const capsule = hover();
        capsule.hovering = true;
        tryCompare(capsule, "expanded", true, 300);

        capsule.fold();
        wait(400);
        compare(capsule.expanded, false);
    }

    // Folding it while it is about to expand keeps it folded.
    function test_foldingBeforeItExpandsKeepsItFolded() {
        const capsule = hover();
        capsule.hovering = true;
        wait(50);

        capsule.fold();
        wait(300);
        compare(capsule.expanded, false);
    }

    // Once the pointer has left it, coming back expands it again.
    function test_leavingAndComingBackExpandsItAgain() {
        const capsule = hover();
        capsule.hovering = true;
        tryCompare(capsule, "expanded", true, 300);
        capsule.fold();

        capsule.hovering = false;
        wait(50);
        capsule.hovering = true;
        tryCompare(capsule, "expanded", true, 300);
    }
}
