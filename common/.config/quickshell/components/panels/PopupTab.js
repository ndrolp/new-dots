.pragma library
.import "../BarPosition.js" as BarPosition
.import "../../config/BarProfileModel.js" as BarProfileModel

// A tabbed popup: on a transparent bar whose bar elements draw pills, a popup
// grows out of the pill of the bar element that opened it (or of its group's
// background, when it is in one) like a tab opening into a sheet. While it is
// open the pill keeps its rounded corners towards the screen edge and loses
// the ones towards the popup; the popup starts right at the pill with a short
// neck as wide as the pill, which flares out into the popup's body with small
// curved joins. Both are painted in the pill's color and, when the pill is
// outlined, carry its line round the outside, never across the seam.
//
// A popup narrower than its pill, with room left at both of the pill's
// rounded ends, hangs from the pill instead: it keeps its own width, sits
// within the pill clear of its rounded corners, and joins it as an attached
// popup joins the bar (PopupOutline.attachedPath); the pill keeps all its
// corners, and its line leaves out the stretch the popup hangs from.
//
// Shapes are worked out for a bar on top, `along` the bar and `away` from the
// screen edge it sits on, then laid on the Bar position (BarPosition.point).

// Whether popups on this bar profile are tabbed: on a transparent bar whose
// elements draw pills. Takes the bar profile, { barStyle, pillsTransparent }.
function tabbed(bar) {
    return BarProfileModel.elementPillsDrawn(bar) && !BarProfileModel.opaque(bar);
}

// How far inside an outline its line runs: half its 1px width, so it covers
// the outline's outermost pixel, as the pill's own border does.
var borderInset = 0.5;

// Whether a popup `length` long along the bar, its joins' room included,
// hangs from its pill: it fits within the pill, clear of the pill's rounded
// ends. Takes the pill's { length, radius }, `radius` already no more than
// half its size.
function hangs(length, pill) {
    return length <= pill.length - 2 * pill.radius;
}

// How much longer than the pill a flaring popup is at least, along the bar, so
// its joins and corners fit beside the neck: both of them, at both ends.
function minimumLength(pillLength, radius, joinRadius) {
    return pillLength + 2 * (radius + joinRadius);
}

function point(along, away) {
    return { along: along, away: away };
}

function curve(along, away, controlAlong, controlAway) {
    return { along: along, away: away, controlAlong: controlAlong, controlAway: controlAway };
}

// A circular corner of `radius`, from wherever the path is to { along, away },
// turning clockwise as laid on a top bar, or the other way when `back`.
function arc(along, away, radius, back) {
    return { along: along, away: away, radius: radius, back: back === true };
}

// Lays an outline in `along` and `away` on the Bar position, in a box
// `boxDepth` deep: { start, segments, closed } with { x, y } lines,
// { x, y, controlX, controlY } curves and { x, y, radius, sweep } arcs.
function lay(barPosition, boxDepth, outline) {
    // Laid on a bottom or a side bar the outline is mirrored, unless both
    // (a right bar turns it instead), and an arc turns the other way.
    const mirrored = BarPosition.sideBar(barPosition) !== BarPosition.reversed(barPosition);

    function laid(item) {
        const to = BarPosition.point(barPosition, item.along, item.away, boxDepth);
        if (item.radius !== undefined)
            return { x: to.x, y: to.y, radius: item.radius, sweep: mirrored !== item.back ? 0 : 1 };
        if (item.controlAlong === undefined)
            return { x: to.x, y: to.y };
        const control = BarPosition.point(barPosition, item.controlAlong, item.controlAway, boxDepth);
        return { x: to.x, y: to.y, controlX: control.x, controlY: control.y };
    }

    return {
        start: laid(outline.start),
        segments: outline.segments.map(laid),
        closed: outline.closed
    };
}

// A laid outline as an SVG path, for a Shape's PathSvg.
function svg(path) {
    const number = value => Math.round(value * 1000) / 1000;
    const parts = ["M " + number(path.start.x) + " " + number(path.start.y)];

    for (const segment of path.segments) {
        if (segment.radius !== undefined)
            parts.push("A " + number(segment.radius) + " " + number(segment.radius) + " 0 0 "
                + segment.sweep + " " + number(segment.x) + " " + number(segment.y));
        else if (segment.controlX !== undefined)
            parts.push("Q " + number(segment.controlX) + " " + number(segment.controlY) + " "
                + number(segment.x) + " " + number(segment.y));
        else
            parts.push("L " + number(segment.x) + " " + number(segment.y));
    }
    if (path.closed)
        parts.push("Z");
    return parts.join(" ");
}

// The pill while its popup grows out of it: `length` along the bar and
// `depth` across it, its corners towards the screen edge round (as the pill's
// own, never more than half its size) and, while the popup flares out of it,
// square towards the popup. `inset` pulls it in by that much on every side but
// the one towards the popup, for its line.
function pillOutline(pill, inset) {
    const near = Math.max(0, Math.min(pill.radius, pill.depth / 2, pill.length / 2) - inset);
    const first = inset;
    const last = pill.length - inset;
    const top = inset;

    return {
        start: point(first, pill.depth),
        segments: [
            point(first, top + near),
            arc(first + near, top, near),
            point(last - near, top),
            arc(last, top + near, near),
            point(last, pill.depth)
        ]
    };
}

// The pill while a popup hangs from it: all its corners round, and its line
// (with an `inset`) running from the end of the `gap` the popup hangs from,
// { start, end } along the pill, round to its start.
function hungOutline(pill, inset) {
    const corner = Math.max(0, Math.min(pill.radius, pill.depth / 2, pill.length / 2) - inset);
    const first = inset;
    const last = pill.length - inset;
    const top = inset;
    const bottom = pill.depth - inset;

    if (!pill.gap) {
        return {
            start: point(first, bottom - corner),
            segments: [
                point(first, top + corner),
                arc(first + corner, top, corner),
                point(last - corner, top),
                arc(last, top + corner, corner),
                point(last, bottom - corner),
                arc(last - corner, bottom, corner),
                point(first + corner, bottom),
                arc(first, bottom - corner, corner)
            ]
        };
    }

    const gapStart = Math.max(first + corner, pill.gap.start);
    const gapEnd = Math.min(last - corner, pill.gap.end);
    return {
        start: point(gapEnd, bottom),
        segments: [
            point(last - corner, bottom),
            arc(last, bottom - corner, corner, true),
            point(last, top + corner),
            arc(last - corner, top, corner, true),
            point(first + corner, top),
            arc(first, top + corner, corner, true),
            point(first, bottom - corner),
            arc(first + corner, bottom, corner, true),
            point(gapStart, bottom)
        ]
    };
}

// The pill's fill as a laid path in its own box. Takes { barPosition, length,
// depth, radius, gap }: `gap`, the stretch { start, end } along it a popup
// hangs from, or null while one flares out of it.
function pillPath(pill) {
    const outline = pill.gap ? hungOutline(Object.assign({}, pill, { gap: null }), 0) : pillOutline(pill, 0);
    return lay(pill.barPosition, pill.depth, Object.assign(outline, { closed: true }));
}

// The pill's line: round it but for where the popup's line runs on, its whole
// side towards a flaring popup or the stretch a hanging one hangs from. Takes
// pillPath's pill.
function pillBorder(pill) {
    const outline = pill.gap ? hungOutline(pill, borderInset) : pillOutline(pill, borderInset);
    return lay(pill.barPosition, pill.depth, Object.assign(outline, { closed: false }));
}

// The popup's outline in `along` and `away`, `away` from the pill's side
// towards it. Its body is `length` along the bar; the neck runs from
// neck.start to neck.end along it, as wide as the pill. The whole of it has
// unfolded `unfolded` from the pill: first the neck, its joins growing up to
// `joinRadius`, then the body, its corners growing up to `radius` and never
// more than half of what has unfolded of it. A neck within half a pixel of an
// end of the body runs straight into its side, with no join or corner there;
// one closer to an end than its join and corner shrinks them to fit. `inset`
// pulls it in by that much on every side but the pill's, for its line.
function bodyOutline(body, inset) {
    const unfolded = Math.max(0, body.unfolded);
    const join = Math.max(0, Math.min(body.joinRadius, unfolded));
    const first = inset;
    const last = body.length - inset;
    const bottom = Math.max(join, unfolded - inset);
    const corner = Math.max(0, Math.min(body.radius, (bottom - join) / 2, (last - first) / 2));
    let neckStart = Math.max(first, body.neck.start + inset);
    let neckEnd = Math.min(last, body.neck.end - inset);

    // Room beside the neck, at each end, for a join and then a corner.
    function beside(room) {
        if (room < 0.5)
            return { join: 0, corner: 0, straight: true };
        const sideJoin = Math.min(join, room);
        return { join: sideJoin, corner: Math.min(corner, room - sideJoin), straight: false };
    }

    const startSide = beside(neckStart - first);
    const endSide = beside(last - neckEnd);
    if (startSide.straight)
        neckStart = first;
    if (endSide.straight)
        neckEnd = last;

    return {
        start: point(neckStart, 0),
        segments: [
            point(neckStart, join - startSide.join),
            curve(neckStart - startSide.join, join, neckStart, join),
            point(first + startSide.corner, join),
            curve(first, join + startSide.corner, first, join),
            point(first, bottom - corner),
            curve(first + corner, bottom, first, bottom),
            point(last - corner, bottom),
            curve(last, bottom - corner, last, bottom),
            point(last, join + endSide.corner),
            curve(last - endSide.corner, join, last, join),
            point(neckEnd + endSide.join, join),
            curve(neckEnd, join - endSide.join, neckEnd, join),
            point(neckEnd, 0)
        ]
    };
}

// Where the popup's outline is drawn, relative to its surface: the neck sits
// `joinRadius` towards the pill from the surface, the body on the surface,
// and only what has unfolded. Takes bodyPath's body. Returns { x, y, width,
// height }.
function bodyBox(body) {
    const sideBar = BarPosition.sideBar(body.barPosition);
    return BarPosition.area(body.barPosition, {
        along: 0,
        away: -body.joinRadius,
        length: body.length,
        depth: boxDepth(body)
    }, sideBar ? body.width : body.height);
}

function boxDepth(body) {
    return Math.ceil(Math.max(0, body.unfolded));
}

// The popup's fill. Takes { barPosition, width, height (the surface's),
// length (along the bar), unfolded, neck: { start, end }, radius,
// joinRadius }. Returns bodyBox, and in it the laid path.
function bodyPath(body) {
    return Object.assign(bodyBox(body), lay(body.barPosition, boxDepth(body),
        Object.assign(bodyOutline(body, 0), { closed: true })));
}

// The popup's line: round it but for the seam with the pill. Takes bodyPath's
// body. Returns bodyBox, and in it the laid path.
function bodyBorder(body) {
    return Object.assign(bodyBox(body), lay(body.barPosition, boxDepth(body),
        Object.assign(bodyOutline(body, borderInset), { closed: false })));
}
