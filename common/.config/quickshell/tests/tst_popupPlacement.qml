import QtQuick
import QtTest
import "../components/panels/PopupPlacement.js" as PopupPlacement

// A popup opens away from the bar, towards the inside of the screen, centred on
// the bar element that opened it, whatever zone it sits in, shifted along the
// bar to stay on screen and clear of the bar's rounded ends. A popup whose
// element isn't on the bar opens at an end of the bar.
TestCase {
    name: "PopupPlacement"

    // A 1920 px wide bar, 40 px tall, with 12 px of horizontal padding.
    readonly property var bar: ({
        barPosition: "top",
        window: { width: 1920, height: 40 },
        thickness: 40,
        padding: 12,
        spacing: 8
    })
    // The same bar on each edge of a 1920x1080 screen.
    readonly property var windows: ({
        top: { width: 1920, height: 40 },
        bottom: { width: 1920, height: 40 },
        left: { width: 40, height: 1080 },
        right: { width: 40, height: 1080 }
    })

    function placement(fields) {
        return Object.assign({
            popupWidth: 400,
            popupHeight: 300,
            trigger: { start: 900, length: 120 },
            edge: "right"
        }, bar, fields);
    }

    // A popup of the bar on the given edge, its element centred at 550 along
    // the bar.
    function placedOn(barPosition, fields) {
        return PopupPlacement.position(placement(Object.assign({
            barPosition: barPosition,
            window: windows[barPosition],
            trigger: { start: 500, length: 100 }
        }, fields)));
    }

    function test_aPopupOpensCenteredUnderItsBarElement() {
        compare(PopupPlacement.position(placement({})).x, 760);
    }

    function test_aPopupNearTheLeftEndShiftsRightToStayOnScreen() {
        compare(PopupPlacement.position(placement({ trigger: { start: 20, length: 60 } })).x, 12);
    }

    function test_aPopupNearTheRightEndShiftsLeftToStayOnScreen() {
        compare(PopupPlacement.position(placement({ trigger: { start: 1860, length: 60 } })).x, 1508);
    }

    function test_aPopupOfALeftZoneElementOpensUnderIt() {
        compare(PopupPlacement.position(placement({ trigger: { start: 300, length: 60 } })).x, 130);
    }

    function test_aPopupOfARightZoneElementOpensUnderIt() {
        compare(PopupPlacement.position(placement({ trigger: { start: 1600, length: 60 } })).x, 1430);
    }

    function test_aPopupKeepsClearOfTheBarsRoundedEnds() {
        compare(PopupPlacement.position(placement({ radius: 20, trigger: { start: 20, length: 60 } })).x, 20);
        compare(PopupPlacement.position(placement({ radius: 20, trigger: { start: 1860, length: 60 } })).x, 1500);
    }

    function test_aSmallRadiusLeavesThePaddingAsTheMargin() {
        compare(PopupPlacement.position(placement({ radius: 6, trigger: { start: 20, length: 60 } })).x, 12);
    }

    function test_aPopupWhoseElementIsNotOnTheBarOpensAtTheRightEdge() {
        compare(PopupPlacement.position(placement({ trigger: null })).x, 1508);
    }

    function test_aPopupCanOpenAtTheLeftEdgeInstead() {
        compare(PopupPlacement.position(placement({ trigger: null, edge: "left" })).x, 12);
    }

    function test_anEdgePopupKeepsClearOfTheBarsRoundedEnds() {
        compare(PopupPlacement.position(placement({ radius: 20, trigger: null })).x, 1500);
        compare(PopupPlacement.position(placement({ radius: 20, trigger: null, edge: "left" })).x, 20);
    }

    function test_aFloatingPopupOpensJustBelowTheBarContent() {
        compare(PopupPlacement.position(placement({ content: { y: 6, height: 32 } })).y, 46);
    }

    function test_aFloatingPopupWithoutBarContentOpensBelowTheBarHeight() {
        compare(PopupPlacement.position(placement({ content: null })).y, 48);
    }

    function test_popupsAreAttachedOnAnOpaqueBar() {
        verify(PopupPlacement.attached({ barStyle: "opaque" }));
    }

    function test_popupsFloatOnATransparentBar() {
        verify(!PopupPlacement.attached({ barStyle: "transparent" }));
    }

    function test_popupsAreAttachedOnADockedBar() {
        verify(PopupPlacement.attached({ barStyle: "docked" }));
    }

    function test_anAttachedPopupOnATopBarOpensRightAtItsBottomEdge() {
        compare(PopupPlacement.position(placement({ attached: true, content: { y: 6, height: 32 } })).y, 40);
        compare(PopupPlacement.position(placement({ attached: true, content: null })).y, 40);
    }

    function test_anAttachedPopupOpensRightAtTheBar_data() {
        return [
            { tag: "top", x: 350, y: 40 },
            { tag: "bottom", x: 350, y: -300 },
            { tag: "left", x: 40, y: 400 },
            { tag: "right", x: -400, y: 400 }
        ];
    }

    function test_anAttachedPopupOpensRightAtTheBar(data) {
        const placed = placedOn(data.tag, { attached: true, content: null });

        compare(placed.x, data.x);
        compare(placed.y, data.y);
    }

    function test_aFloatingPopupOpensClearOfTheBar_data() {
        return [
            { tag: "top", x: 350, y: 48 },
            { tag: "bottom", x: 350, y: -308 },
            { tag: "left", x: 48, y: 400 },
            { tag: "right", x: -408, y: 400 }
        ];
    }

    function test_aFloatingPopupOpensClearOfTheBar(data) {
        const placed = placedOn(data.tag, { attached: false, content: null });

        compare(placed.x, data.x);
        compare(placed.y, data.y);
    }

    // A transparent bar 6 px from its screen edge, in a window 46 px thick,
    // its 32 px content ending 38 px in from that edge.
    function test_aFloatingPopupOpensJustPastTheBarContent_data() {
        return [
            { tag: "top", window: { width: 1920, height: 46 },
                content: { x: 0, y: 6, width: 1920, height: 32 }, x: 350, y: 46 },
            { tag: "bottom", window: { width: 1920, height: 46 },
                content: { x: 0, y: 8, width: 1920, height: 32 }, x: 350, y: -300 },
            { tag: "left", window: { width: 46, height: 1080 },
                content: { x: 6, y: 0, width: 32, height: 1080 }, x: 46, y: 400 },
            { tag: "right", window: { width: 46, height: 1080 },
                content: { x: 8, y: 0, width: 32, height: 1080 }, x: -400, y: 400 }
        ];
    }

    function test_aFloatingPopupOpensJustPastTheBarContent(data) {
        const placed = placedOn(data.tag, { window: data.window, content: data.content });

        compare(placed.x, data.x);
        compare(placed.y, data.y);
    }

    function test_aPopupOnASideBarShiftsAlongItToStayOnScreen_data() {
        return [
            { tag: "left bar, top end", position: "left", start: 20, y: 12 },
            { tag: "left bar, bottom end", position: "left", start: 1020, y: 768 },
            { tag: "right bar, top end", position: "right", start: 20, y: 12 },
            { tag: "right bar, bottom end", position: "right", start: 1020, y: 768 }
        ];
    }

    function test_aPopupOnASideBarShiftsAlongItToStayOnScreen(data) {
        const placed = placedOn(data.position, { trigger: { start: data.start, length: 60 } });

        compare(placed.y, data.y);
    }

    function test_aPopupOnASideBarKeepsClearOfTheBarsRoundedEnds() {
        compare(placedOn("left", { radius: 20, trigger: { start: 20, length: 60 } }).y, 20);
        compare(placedOn("right", { radius: 20, trigger: { start: 1020, length: 60 } }).y, 760);
    }

    function test_onASideBarTheFallbackMeansTopOrBottom_data() {
        return [
            { tag: "left bar, left means top", position: "left", edge: "left", y: 12 },
            { tag: "left bar, right means bottom", position: "left", edge: "right", y: 768 },
            { tag: "right bar, left means top", position: "right", edge: "left", y: 12 },
            { tag: "right bar, right means bottom", position: "right", edge: "right", y: 768 }
        ];
    }

    function test_onASideBarTheFallbackMeansTopOrBottom(data) {
        const placed = placedOn(data.position, { trigger: null, edge: data.edge });

        compare(placed.y, data.y);
    }

    function test_aBottomBarsFallbackIsStillLeftOrRight() {
        compare(placedOn("bottom", { trigger: null, edge: "left" }).x, 12);
        compare(placedOn("bottom", { trigger: null, edge: "right" }).x, 1508);
    }

    function test_thePopupsSpanIsMeasuredAlongTheBar_data() {
        return [
            { tag: "top", start: 350, end: 750 },
            { tag: "bottom", start: 350, end: 750 },
            { tag: "left", start: 400, end: 700 },
            { tag: "right", start: 400, end: 700 }
        ];
    }

    function test_thePopupsSpanIsMeasuredAlongTheBar(data) {
        const placed = placedOn(data.tag, {});

        compare(placed.start, data.start);
        compare(placed.end, data.end);
    }

    function test_aFloatingPopupHasRoomAllAroundItsSurface_data() {
        return [{ tag: "top" }, { tag: "bottom" }, { tag: "left" }, { tag: "right" }];
    }

    function test_aFloatingPopupHasRoomAllAroundItsSurface(data) {
        compare(PopupPlacement.room({ barPosition: data.tag, attached: false, inset: 12, joinRadius: 6 }),
            { top: 12, right: 12, bottom: 12, left: 12 });
    }

    function test_anAttachedPopupTouchesTheBarWithRoomOnlyForItsCurvedJoins_data() {
        return [
            { tag: "top", room: { top: 0, right: 6, bottom: 0, left: 6 } },
            { tag: "bottom", room: { top: 0, right: 6, bottom: 0, left: 6 } },
            { tag: "left", room: { top: 6, right: 12, bottom: 6, left: 0 } },
            { tag: "right", room: { top: 6, right: 0, bottom: 6, left: 12 } }
        ];
    }

    function test_anAttachedPopupTouchesTheBarWithRoomOnlyForItsCurvedJoins(data) {
        compare(PopupPlacement.room({ barPosition: data.tag, attached: true, inset: 12, joinRadius: 6 }),
            data.room);
    }

    function test_aDistanceTowardsTheBar_data() {
        return [
            { tag: "top", offset: { x: 0, y: -8 } },
            { tag: "bottom", offset: { x: 0, y: 8 } },
            { tag: "left", offset: { x: -8, y: 0 } },
            { tag: "right", offset: { x: 8, y: 0 } }
        ];
    }

    function test_aDistanceTowardsTheBar(data) {
        compare(PopupPlacement.towardsBar(data.tag, 8), data.offset);
    }

    // A control center on a side bar of 1080 px, switching stages between 300
    // and 700 px long: the window is held 700 long and the popup resizes in it.
    // Its element is in the middle of the bar, or near either end.
    function test_aHeldPopupStaysSteadyOnASideBar_data() {
        const cases = [
            { tag: "bell in the middle", trigger: { start: 500, length: 30 } },
            { tag: "bell near the top", trigger: { start: 16, length: 30 } },
            { tag: "bell near the bottom", trigger: { start: 1040, length: 30 } },
            { tag: "no bell", trigger: null }
        ];

        return ["left", "right"].reduce((all, position) => all.concat(cases.map(item =>
            ({ tag: position + ", " + item.tag, position: position, trigger: item.trigger }))), []);
    }

    function test_aHeldPopupStaysSteadyOnASideBar(data) {
        const fields = { trigger: data.trigger, popupHeight: 700 };
        const held = placedOn(data.position, fields);

        for (let length = 300; length <= 700; length += 10) {
            const placed = placedOn(data.position, Object.assign({ restingHeight: length }, fields));
            const resting = placedOn(data.position, { trigger: data.trigger, popupHeight: length });
            const tag = "resting at " + length;

            compare(placed.y, held.y, tag + ": the window holds still");
            compare(placed.x, held.x, tag + ": the window holds still across the bar");
            compare(placed.start, resting.y, tag + ": the popup is where it rests");
            compare(placed.end, resting.y + length, tag + ": the popup ends where it rests");
            compare(placed.y + placed.surfaceShift, resting.y, tag + ": the surface is where it rests");
            verify(placed.surfaceShift >= 0, tag + ": the surface starts in the window");
            verify(placed.surfaceShift + length <= 700, tag + ": the surface ends in the window");
            verify(placed.start >= 12, tag + ": it stays on screen at the start");
            verify(placed.end <= 1080 - 12, tag + ": it stays on screen at the end");
        }
    }

    function test_aPopupNotHeldSitsAtTheStartOfItsWindow_data() {
        return [{ tag: "top" }, { tag: "bottom" }, { tag: "left" }, { tag: "right" }];
    }

    function test_aPopupNotHeldSitsAtTheStartOfItsWindow(data) {
        compare(placedOn(data.tag, {}).surfaceShift, 0);
        compare(placedOn(data.tag, { restingHeight: 300 }).surfaceShift, 0);
    }

    // The hold runs away from a top or bottom bar, so nothing moves along it.
    function test_aHoldDoesntMoveAPopupAlongATopOrBottomBar_data() {
        return [{ tag: "top" }, { tag: "bottom" }];
    }

    function test_aHoldDoesntMoveAPopupAlongATopOrBottomBar(data) {
        const placed = placedOn(data.tag, { popupHeight: 700, restingHeight: 300 });
        const window = placedOn(data.tag, { popupHeight: 700 });

        compare(placed.surfaceShift, 0);
        compare(placed.x, window.x);
        compare(placed.y, window.y);
        compare(placed.start, window.start);
        compare(placed.end, window.end);
    }

    // A popup's window is as wide on every Bar position, and so are its contents.
    function test_anAttachedPopupIsAsWideOnEveryBarPosition_data() {
        return [{ tag: "bottom" }, { tag: "left" }, { tag: "right" }];
    }

    function test_anAttachedPopupIsAsWideOnEveryBarPosition(data) {
        const room = barPosition => PopupPlacement.room({
            barPosition: barPosition, attached: true, inset: 12, joinRadius: 6
        });
        const across = fields => fields.left + fields.right;

        compare(across(room(data.tag)), across(room("top")));
    }

    function test_aTriggerIsMeasuredAlongTheBar_data() {
        return [
            { tag: "top", span: { start: 130, length: 60 } },
            { tag: "bottom", span: { start: 130, length: 60 } },
            { tag: "left", span: { start: 56, length: 24 } },
            { tag: "right", span: { start: 56, length: 24 } }
        ];
    }

    function test_aTriggerIsMeasuredAlongTheBar(data) {
        const content = { x: 10, y: 6 };
        const element = { x: 120, y: 50, width: 60, height: 24 };

        compare(PopupPlacement.triggerSpan(data.tag, content, element), data.span);
    }

    function test_nothingTriggersAPopupWhoseElementIsntOnTheBar() {
        compare(PopupPlacement.triggerSpan("left", { x: 0, y: 0 }, null), null);
    }

    // A capsule's row in its bar window: 320 px long in the middle of a
    // 1920 px wide window, 32 px deep, 6 px from a top edge or 2 px from the
    // window's top on a bottom one.
    function insidePlaced(barPosition, fields) {
        return PopupPlacement.position(placement(Object.assign({
            barPosition: barPosition,
            inside: true,
            capsule: { x: 800, y: barPosition === "top" ? 6 : 2, width: 320, height: 32 },
            trigger: { start: 1500, length: 60 }
        }, fields)));
    }

    function test_popupsAreInsideOnlyOnACapsule_data() {
        return [
            { tag: "capsule", inside: true },
            { tag: "opaque", inside: false },
            { tag: "transparent", inside: false },
            { tag: "docked", inside: false }
        ];
    }

    function test_popupsAreInsideOnlyOnACapsule(data) {
        compare(PopupPlacement.inside({ barStyle: data.tag }), data.inside);
    }

    // Inside a capsule a popup is centred on the capsule, not on the bar
    // element that opened it, and takes the same stretch of the bar.
    function test_aPopupInsideACapsuleIsCentredOnIt() {
        const placed = insidePlaced("top");

        compare(placed.x, 760);
        compare(placed.start, 760);
        compare(placed.end, 1160);
    }

    // It sits right under the capsule's row on a top bar, with no gap, and
    // right above it on a bottom one.
    function test_aPopupInsideACapsuleSitsRightPastItsRow_data() {
        return [
            { tag: "top", y: 38 },
            { tag: "bottom", y: -298 }
        ];
    }

    function test_aPopupInsideACapsuleSitsRightPastItsRow(data) {
        compare(insidePlaced(data.tag).y, data.y);
    }

    // The capsule draws round it, so it leaves no room round its surface.
    function test_aPopupInsideACapsuleHasNoRoomAroundItsSurface() {
        compare(PopupPlacement.room({ barPosition: "top", inside: true, attached: false, inset: 12, joinRadius: 6 }),
            { top: 0, right: 0, bottom: 0, left: 0 });
    }

    // A tabbed popup's pill: 60 px from 900 along a top bar, its side
    // towards the popup 34 px from the screen edge.
    readonly property var tabPill: ({ start: 900, length: 60, reach: 34 })

    function test_aTabbedPopupStartsRightAtItsPill() {
        compare(PopupPlacement.position(placement({ tab: tabPill })).y, 34);
    }

    function test_aTabbedPopupIsCentredOnItsElement() {
        compare(PopupPlacement.position(placement({ tab: tabPill })).x, 760);
    }

    function test_aTabbedPopupCoversAGroupWiderThanItsElementAllows() {
        // Centred on the element (900-1020) it would start at 760; its
        // group's background runs from 600, so it starts there instead.
        const placed = PopupPlacement.position(placement({ tab: { start: 600, length: 500, reach: 34 },
            popupWidth: 532 }));
        compare(placed.x, 600);
    }

    function test_aTabbedPopupCoversAPillPastTheBarsMargin() {
        const placed = PopupPlacement.position(placement({ trigger: { start: 4, length: 40 },
            tab: { start: 4, length: 40, reach: 34 } }));
        compare(placed.x, 4);
    }

    function test_aTabbedPopupIsLongEnoughForItsJoinsAndCorners() {
        const width = tab => PopupPlacement.width({ barPosition: "top", popupWidth: 300, tab: tab,
            radius: 12, joinRadius: 6 });
        compare(width({ start: 0, length: 60 }), 300);
        compare(width({ start: 0, length: 400 }), 436);
    }

    function test_onASideBarATabbedPopupIsWiderByItsNeck() {
        compare(PopupPlacement.width({ barPosition: "left", popupWidth: 300, tab: { start: 0, length: 400 },
            radius: 12, joinRadius: 6 }), 306);
    }

    function test_aTabbedPopupHasRoomOnlyForItsNeck_data() {
        return [
            { tag: "top", room: { top: 6, right: 0, bottom: 0, left: 0 } },
            { tag: "bottom", room: { top: 0, right: 0, bottom: 6, left: 0 } },
            { tag: "left", room: { top: 0, right: 0, bottom: 0, left: 6 } },
            { tag: "right", room: { top: 0, right: 6, bottom: 0, left: 0 } }
        ];
    }

    function test_aTabbedPopupHasRoomOnlyForItsNeck(data) {
        compare(PopupPlacement.room({ barPosition: data.tag, tabbed: true, attached: false, inset: 12,
            joinRadius: 6 }), data.room);
    }

    function test_aTabsPillIsMeasuredFromTheScreenEdge_data() {
        const pill = { x: 100, y: 4, width: 60, height: 30 };
        const sidePill = { x: 4, y: 100, width: 30, height: 60 };
        return [
            { tag: "top", pill: pill, window: windows.top, span: { start: 100, length: 60, reach: 34, radius: 0 } },
            { tag: "bottom", pill: pill, window: windows.bottom, span: { start: 100, length: 60, reach: 36, radius: 0 } },
            { tag: "left", pill: sidePill, window: windows.left, span: { start: 100, length: 60, reach: 34, radius: 0 } },
            { tag: "right", pill: sidePill, window: windows.right, span: { start: 100, length: 60, reach: 36, radius: 0 } }
        ];
    }

    function test_aTabsPillIsMeasuredFromTheScreenEdge(data) {
        compare(PopupPlacement.tabSpan(data.tag, data.window, data.pill), data.span);
    }

    function test_aTabsPillIsAsRoundAsItsCornersAreDrawn() {
        compare(PopupPlacement.tabSpan("top", windows.top, { x: 100, y: 4, width: 600, height: 30, radius: 31 }).radius,
            15);
    }

    // A group's background 800 px long from 500, its ends 15 px round, that a
    // 400 px popup hangs from.
    readonly property var hungPill: ({ start: 500, length: 800, reach: 34, radius: 15, hangs: true })

    function test_aPopupHangingFromItsPillKeepsItsOwnWidth() {
        compare(PopupPlacement.width({ barPosition: "top", popupWidth: 400, tab: hungPill, radius: 12,
            joinRadius: 6 }), 400);
    }

    function test_aPopupHangingFromItsPillIsCentredOnItsElement() {
        compare(PopupPlacement.position(placement({ tab: hungPill })).x, 760);
    }

    function test_aPopupHangingFromItsPillStaysClearOfItsRoundEnds() {
        compare(PopupPlacement.position(placement({ trigger: { start: 500, length: 40 }, tab: hungPill })).x, 515);
        compare(PopupPlacement.position(placement({ trigger: { start: 1260, length: 40 }, tab: hungPill })).x, 885);
    }

    function test_aPopupHangingFromItsPillStartsRightAtIt() {
        compare(PopupPlacement.position(placement({ tab: hungPill })).y, 34);
    }
}
