.pragma library
.import "../BarPosition.js" as BarPosition
.import "../../config/BarProfileModel.js" as BarProfileModel
.import "PopupTab.js" as PopupTab

// Where a popup opens in its bar window, from the Bar position: away from the
// bar, towards the inside of the screen; along the bar, centred on the bar
// element that opened it, whatever zone it sits in, shifted to stay on screen;
// at an end of the bar when its element isn't on the bar. Either way it keeps clear
// of the bar's rounded ends. On an opaque or docked bar popups are attached:
// they hang from the bar itself. On a transparent bar they are tabbed: they
// grow out of their bar element's pill, or of its group's background
// (PopupTab.js); without a pill to grow from, they float. On a capsule
// they are inside it: centred on it, right past its row, and the capsule grows
// round them.

// Takes the bar profile of the popup's monitor, { barStyle }.
function attached(bar) {
    return BarProfileModel.opaque(bar) || BarProfileModel.docked(bar);
}

// Whether popups open inside the capsule. Takes the bar profile, { barStyle }.
function inside(bar) {
    return BarProfileModel.capsule(bar);
}

// The panels that open inside a capsule in place of full-screen ones: they
// keep their own size there.
var ownSizePanels = Object.freeze(["launcher", "unifiedSearch", "quickSearch", "wallpapers",
    "colorschemes", "clipboard", "powerMenu", "settings", "audioOutputs"]);

// How much wider than its own a popup inside a capsule gets while the
// capsule's row is expanded again round it.
var expandedRowGrowth = 40;

// How wide a popup's window is. Outside a capsule, its own `popupWidth`.
// Inside one, every popup but the ownSizePanels takes its own width with the
// row at rest, and `expandedRowGrowth` more while the row is expanded
// (`rowExpanded`), never narrower than the capsule round its row now,
// `capsuleWidth`. Takes { popup, popupWidth, inside, rowExpanded,
// capsuleWidth }. A tabbed popup hanging from its pill (`tab.hangs`) keeps
// its own width. One flaring out of it (`tab`, its pill's { start, length }
// along the bar) is never shorter along a top or bottom bar than its pill with room
// for its joins and corners beside it (PopupTab.minimumLength, with `radius`
// and `joinRadius`); on a side bar its neck takes `joinRadius` of its width,
// so it is that much wider.
function width(given) {
    if (given.tab && given.tab.hangs)
        return given.popupWidth;
    if (given.tab) {
        if (BarPosition.sideBar(given.barPosition))
            return given.popupWidth + given.joinRadius;
        return Math.max(given.popupWidth,
            PopupTab.minimumLength(given.tab.length, given.radius, given.joinRadius));
    }
    if (!given.inside || ownSizePanels.indexOf(given.popup) !== -1)
        return given.popupWidth;
    const own = given.popupWidth + (given.rowExpanded ? expandedRowGrowth : 0);
    return Math.max(own, given.capsuleWidth || 0);
}

// A popup inside a capsule placed as one floating right past the capsule's
// row, with no gap, and centred on the row whatever element opened it.
function insidePlacement(placement) {
    const capsule = placement.capsule;
    const sideBar = BarPosition.sideBar(placement.barPosition);

    return Object.assign({}, placement, {
        attached: false,
        spacing: 0,
        content: capsule,
        trigger: sideBar
            ? { start: capsule.y, length: capsule.height }
            : { start: capsule.x, length: capsule.width }
    });
}

// A tabbed popup flaring out of its pill opens wherever it covers the whole
// pill: from where it would start, `along`, it moves just far enough to, even
// past the bar's margins. One hanging from its pill moves just far enough to
// stay within it, clear of its rounded ends. Any other popup stays at `along`.
function coveringTab(placement, along, popupLength) {
    const tab = placement.tab;
    if (!tab)
        return along;
    if (tab.hangs)
        return Math.max(tab.start + tab.radius,
            Math.min(along, tab.start + tab.length - tab.radius - popupLength));
    return Math.min(tab.start, Math.max(along, tab.start + tab.length - popupLength));
}

// A tabbed popup's pill as position takes it, { start, length, reach,
// radius }: `radius` as round as its corners are drawn, never more than half
// its size. Takes the Bar position, the bar window's { width, height } and the
// pill's { x, y, width, height, radius } in it.
function tabSpan(barPosition, window, pill) {
    const radius = Math.max(0, Math.min(pill.radius || 0, pill.width / 2, pill.height / 2));
    const reachBy = {
        top: pill.y + pill.height,
        bottom: window.height - pill.y,
        left: pill.x + pill.width,
        right: window.width - pill.x
    };
    return BarPosition.sideBar(barPosition)
        ? { start: pill.y, length: pill.height, reach: reachBy[barPosition], radius: radius }
        : { start: pill.x, length: pill.width, reach: reachBy[barPosition] || reachBy.top, radius: radius };
}

// A distance as an { x, y } offset pointing at the bar.
function towardsBar(barPosition, distance) {
    return BarPosition.point(barPosition, 0, -distance, 0);
}

// How close to the bar's ends a popup may open: the padding, or the bar's
// radius when its rounded ends reach further in.
function margin(placement) {
    return Math.max(placement.padding, placement.radius || 0);
}

// Where along the bar a popup of this length starts. `edge` is the end of the
// bar it opens at without a trigger: "left" or "right", the zones' names, so on
// a side bar left is the top and right the bottom.
function start(placement, popupLength, barLength) {
    const trigger = placement.trigger;
    const clear = margin(placement);
    const far = Math.max(clear, barLength - popupLength - clear);

    if (!trigger)
        return placement.edge === "left" ? clear : far;

    return Math.max(clear, Math.min(
        barLength - popupLength - clear,
        trigger.start + (trigger.length - popupLength) / 2
    ));
}

// How far the popup's near side is from the side of the bar window on the
// screen's edge.
function reach(placement) {
    const content = placement.content;

    if (placement.tab)
        return placement.tab.reach;

    if (placement.attached)
        return placement.thickness;

    if (!content)
        return placement.thickness + placement.spacing;

    const contentEnd = {
        top: content.y + content.height,
        bottom: placement.window.height - content.y,
        left: content.x + content.width,
        right: placement.window.width - content.x
    }[placement.barPosition];

    return contentEnd + placement.spacing;
}

// Takes { barPosition, popupWidth, popupHeight, restingHeight, edge, attached,
// window: { width, height } (the bar window), thickness (the bar's),
// padding, radius, spacing,
// trigger: { start, length } | null (the bar element, along the bar in bar
// window coordinates; null when it isn't on the bar),
// content: { x, y, width, height } | null (the bar content the elements sit in),
// tab: { start, length, reach, radius, hangs } | null (a tabbed popup's pill:
// along the bar, how far its side towards the popup is from the window's side
// on the screen's edge, how round its ends are (PopupPlacement.tabSpan), and
// whether the popup hangs from it (PopupTab.hangs)),
// inside (on a capsule), capsule: { x, y, width, height } (its row, in the bar
// window, when inside) }.
// `popupHeight` is the window's height and `restingHeight` what it would be
// without a hold (see PopupFrame.heldHeight), the same when left out.
// Returns the popup window's { x, y } in the bar window, the { start, end } the
// popup spans along the bar and `surfaceShift`, how far along the bar its surface
// sits from the start of the window. On a side bar a hold runs along the bar: a
// popup's place along it follows its resting length, and the window is placed
// for the held one, so it holds still around that whole stretch. No longer than
// that, a resting popup always fits inside it.
function position(given) {
    const placement = given.inside ? insidePlacement(given) : given;
    const barPosition = placement.barPosition;
    const sideBar = BarPosition.sideBar(barPosition);
    const barLength = sideBar ? placement.window.height : placement.window.width;
    const length = sideBar ? placement.popupHeight : placement.popupWidth;
    const resting = !sideBar ? length
        : placement.restingHeight === undefined ? placement.popupHeight : placement.restingHeight;
    const along = coveringTab(placement, start(placement, length, barLength), length);
    const restingStart = coveringTab(placement, start(placement, resting, barLength), resting);
    const area = BarPosition.area(barPosition, {
        along: along,
        away: reach(placement),
        length: length,
        depth: sideBar ? placement.popupWidth : placement.popupHeight
    }, sideBar ? placement.window.width : placement.window.height);

    return {
        x: area.x,
        y: area.y,
        start: restingStart,
        end: restingStart + resting,
        surfaceShift: restingStart - along
    };
}

// The room around the surface inside the popup window, { top, right, bottom,
// left }. A floating popup keeps the inset all around; an attached one touches
// the bar and leaves room only beside it, for the curved corners that join it
// to the bar. The window's width counts that room on any Bar position, so a side
// bar, whose joins are above and below it, leaves as much free on the far side
// and the contents are as wide as on top. One inside a capsule leaves none: the
// capsule is drawn round it. A tabbed one leaves `joinRadius` towards the
// bar, for its neck, and none elsewhere. Takes { barPosition, attached,
// inside, tabbed, inset, joinRadius }.
function room(placement) {
    if (placement.inside)
        return { top: 0, right: 0, bottom: 0, left: 0 };

    if (placement.tabbed)
        return BarPosition.sides(placement.barPosition, placement.joinRadius, 0, 0);

    if (!placement.attached)
        return { top: placement.inset, right: placement.inset, bottom: placement.inset, left: placement.inset };

    const join = placement.joinRadius;

    return BarPosition.sides(placement.barPosition, 0, BarPosition.sideBar(placement.barPosition) ? join * 2 : 0, join);
}

// The stretch of the bar an element takes, { start, length } in bar window
// coordinates. Takes the Bar position, the bar content the element sits in and
// its { x, y, width, height } there, or null when it isn't on the bar.
function triggerSpan(barPosition, content, element) {
    if (!element)
        return null;

    return BarPosition.sideBar(barPosition)
        ? { start: content.y + element.y, length: element.height }
        : { start: content.x + element.x, length: element.width };
}
