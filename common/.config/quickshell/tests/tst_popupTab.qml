import QtQuick
import QtTest
import "../components/panels/PopupTab.js" as PopupTab

// A tabbed popup on a transparent bar grows out of its bar element's pill: the
// pill keeps its round corners towards the screen edge and squares the ones
// towards the popup, and the popup's neck, as wide as the pill, flares out
// into its body with small joins. Neither line crosses the seam.
TestCase {
    name: "PopupTab"

    // A laid path as points: [x, y] lines, [x, y, controlX, controlY] curves
    // and [x, y, "arc", radius, sweep] arcs, from the start.
    function points(path) {
        return [[path.start.x, path.start.y]].concat(path.segments.map(segment =>
            segment.radius !== undefined ? [segment.x, segment.y, "arc", segment.radius, segment.sweep]
                : segment.controlX === undefined ? [segment.x, segment.y]
                : [segment.x, segment.y, segment.controlX, segment.controlY]));
    }

    // A 300x200 popup on a top bar, fully unfolded (its 6 px neck too), its
    // neck from 100 to 160 along it.
    function body(fields) {
        return Object.assign({
            barPosition: "top",
            width: 300,
            height: 200,
            length: 300,
            unfolded: 206,
            neck: { start: 100, end: 160 },
            radius: 12,
            joinRadius: 6
        }, fields);
    }

    function test_onlyATransparentBarWithPillsTabsItsPopups_data() {
        return [
            { tag: "transparent", bar: { barStyle: "transparent" }, tabbed: true },
            { tag: "transparent pills", bar: { barStyle: "transparent", pillsTransparent: true }, tabbed: false },
            { tag: "opaque", bar: { barStyle: "opaque" }, tabbed: false },
            { tag: "docked", bar: { barStyle: "docked" }, tabbed: false },
            { tag: "capsule", bar: { barStyle: "capsule" }, tabbed: false }
        ];
    }

    function test_onlyATransparentBarWithPillsTabsItsPopups(data) {
        compare(PopupTab.tabbed(data.bar), data.tabbed);
    }

    function test_aTabbedPopupLeavesRoomBesideThePillForItsJoinsAndCorners() {
        compare(PopupTab.minimumLength(60, 12, 6), 96);
    }

    function test_thePillKeepsRoundCornersTowardsTheScreenEdgeOnly() {
        const path = PopupTab.pillPath({ barPosition: "top", length: 60, depth: 30, radius: 8 });
        verify(path.closed);
        compare(points(path), [
            [0, 30], [0, 8], [8, 0, "arc", 8, 1], [52, 0], [60, 8, "arc", 8, 1], [60, 30]
        ]);
    }

    function test_aPillRoundsByAtMostHalfItsDepth() {
        const path = PopupTab.pillPath({ barPosition: "top", length: 60, depth: 30, radius: 31 });
        compare(points(path)[1], [0, 15]);
        compare(points(path)[2], [15, 0, "arc", 15, 1]);
    }

    function test_thePillsLineLeavesOutItsSideTowardsThePopup() {
        const path = PopupTab.pillBorder({ barPosition: "top", length: 60, depth: 30, radius: 8 });
        verify(!path.closed);
        compare(points(path), [
            [0.5, 30], [0.5, 8], [8, 0.5, "arc", 7.5, 1], [52, 0.5], [59.5, 8, "arc", 7.5, 1], [59.5, 30]
        ]);
    }

    function test_thePillTurnsWithTheBar_data() {
        return [
            { tag: "bottom", barPosition: "bottom", first: [0, 0], second: [0, 22], sweep: 0 },
            { tag: "left", barPosition: "left", first: [30, 0], second: [8, 0], sweep: 0 },
            { tag: "right", barPosition: "right", first: [0, 0], second: [22, 0], sweep: 1 }
        ];
    }

    function test_thePillTurnsWithTheBar(data) {
        const laid = points(PopupTab.pillPath({ barPosition: data.barPosition, length: 60, depth: 30, radius: 8 }));
        compare(laid[0], data.first);
        compare(laid[1], data.second);
        compare(laid[2][4], data.sweep);
    }

    function test_theNeckFlaresIntoTheBody() {
        const path = PopupTab.bodyPath(body({}));
        compare({ x: path.x, y: path.y, width: path.width, height: path.height },
            { x: 0, y: -6, width: 300, height: 206 });
        compare(points(path), [
            [100, 0], [100, 0], [94, 6, 100, 6], [12, 6], [0, 18, 0, 6], [0, 194], [12, 206, 0, 206],
            [288, 206], [300, 194, 300, 206], [300, 18], [288, 6, 300, 6], [166, 6], [160, 0, 160, 6],
            [160, 0]
        ]);
    }

    function test_theBodysLineLeavesOutTheSeamWithThePill() {
        const path = PopupTab.bodyBorder(body({}));
        verify(!path.closed);
        compare(points(path)[0], [100.5, 0]);
        compare(points(path)[points(path).length - 1], [159.5, 0]);
    }

    function test_aNeckAtAnEndOfTheBodyRunsStraightIntoItsSide() {
        const laid = points(PopupTab.bodyPath(body({ neck: { start: 0, end: 60 } })));
        compare(laid[0], [0, 0]);
        compare(laid.slice(1, 6), [[0, 6], [0, 6, 0, 6], [0, 6], [0, 6, 0, 6], [0, 194]]);
    }

    function test_aNeckCloseToAnEndShrinksItsJoinAndCornerToFit() {
        const laid = points(PopupTab.bodyPath(body({ neck: { start: 10, end: 70 } })));
        compare(laid[2], [4, 6, 10, 6]);
        compare(laid[3], [4, 6]);
        compare(laid[4], [0, 10, 0, 6]);
    }

    function test_aNeckWiderThanTheBodyIsCutToIt() {
        const laid = points(PopupTab.bodyPath(body({ neck: { start: -20, end: 320 } })));
        compare(laid[0], [0, 0]);
        compare(laid[laid.length - 1], [300, 0]);
    }

    function test_whileUnfoldingTheNeckComesFirst() {
        const path = PopupTab.bodyPath(body({ unfolded: 4 }));
        compare(path.height, 4);
        const laid = points(path);
        // Joins as deep as what has unfolded, and no body corners yet.
        compare(laid[2], [96, 4, 100, 4]);
        compare(laid[6], [0, 4, 0, 4]);
    }

    function test_aFoldedPopupDrawsNothing() {
        const path = PopupTab.bodyPath(body({ unfolded: 0 }));
        compare(path.height, 0);
        points(path).forEach(laid => compare(laid[1], 0));
    }

    function test_theBodyTurnsWithTheBar_data() {
        return [
            { tag: "bottom", barPosition: "bottom", box: { x: 0, y: 0, width: 300, height: 206 }, start: [100, 206] },
            { tag: "left", barPosition: "left", box: { x: -6, y: 0, width: 206, height: 300 }, start: [0, 100] },
            { tag: "right", barPosition: "right", box: { x: 0, y: 0, width: 206, height: 300 }, start: [206, 100] }
        ];
    }

    function test_theBodyTurnsWithTheBar(data) {
        const sideBar = data.barPosition === "left" || data.barPosition === "right";
        const path = PopupTab.bodyPath(body({
            barPosition: data.barPosition,
            width: sideBar ? 200 : 300,
            height: sideBar ? 300 : 200
        }));
        compare({ x: path.x, y: path.y, width: path.width, height: path.height }, data.box);
        compare(points(path)[0], data.start);
    }

    function test_aPathBecomesSvg() {
        compare(PopupTab.svg({
            start: { x: 0, y: 30 },
            segments: [{ x: 0, y: 8 }, { x: 8, y: 0, radius: 8, sweep: 1 }, { x: 20, y: 5, controlX: 20, controlY: 0 }],
            closed: true
        }), "M 0 30 L 0 8 A 8 8 0 0 1 8 0 Q 20 0 20 5 Z");
    }

    function test_aPopupHangsFromAPillWithRoomForItAndItsRoundEnds() {
        verify(PopupTab.hangs(400, { length: 800, radius: 15 }));
        verify(PopupTab.hangs(770, { length: 800, radius: 15 }));
        verify(!PopupTab.hangs(771, { length: 800, radius: 15 }));
        verify(!PopupTab.hangs(300, { length: 60, radius: 15 }));
    }

    function test_aPillAPopupHangsFromKeepsAllItsCorners() {
        const laid = points(PopupTab.pillPath({ barPosition: "top", length: 200, depth: 30, radius: 8,
            gap: { start: 50, end: 150 } }));
        compare(laid, [
            [0, 22], [0, 8], [8, 0, "arc", 8, 1], [192, 0], [200, 8, "arc", 8, 1], [200, 22],
            [192, 30, "arc", 8, 1], [8, 30], [0, 22, "arc", 8, 1]
        ]);
    }

    function test_aPillsLineLeavesOutWhereAPopupHangsFromIt() {
        const path = PopupTab.pillBorder({ barPosition: "top", length: 200, depth: 30, radius: 8,
            gap: { start: 50, end: 150 } });
        verify(!path.closed);
        const laid = points(path);
        compare(laid[0], [150, 29.5]);
        compare(laid[2], [199.5, 22, "arc", 7.5, 0]);
        compare(laid[laid.length - 1], [50, 29.5]);
    }

    function test_aGapIsKeptOffThePillsRoundEnds() {
        const laid = points(PopupTab.pillBorder({ barPosition: "top", length: 200, depth: 30, radius: 8,
            gap: { start: -10, end: 210 } }));
        compare(laid[0], [192, 29.5]);
        compare(laid[laid.length - 1], [8, 29.5]);
    }
}
