.pragma library
.import "../components/panels/ControlCenterNames.js" as Names
.import "../components/panels/ClockPopupNames.js" as ClockNames

// Which popup is open, on which bar (its panel window) and, for a popup with
// tabs, which tab it shows: at most one at a time across every monitor.
// `tab` is "" for a popup without tabs; a popup with tabs always has one.

const clock = ClockNames.clockPopup;

// The tab each popup with tabs opens on when nothing asks for one.
const defaultTabs = Object.freeze({ [clock.popup]: clock.defaultTab });

// An open popup: `popup` on `window`, showing `tab`. Without a tab it shows
// its default one, or none for a popup without tabs.
function opened(popup, window, tab) {
    return { popup: popup, window: window, tab: tab || defaultTabs[popup] || "" };
}

var none = Object.freeze(opened("", null));

// The bar elements (by element id) that open a popup with tabs, each on its
// own tab: the clock and the pomodoro open the clock popup, on the calendar
// and the pomodoro.
var tabOwners = Object.freeze({
    "clock": Object.freeze({ popup: clock.popup, tab: clock.calendar }),
    "pomodoro": Object.freeze({ popup: clock.popup, tab: clock.pomodoro })
});

function isOpen(open, popup, window) {
    return open.popup === popup && open.window === window;
}

// What a bar element (or IPC) asks for: { popup, tab }, the popup it opens
// and the tab it opens on. A popup asked for by name opens on its default
// tab, or on "" when it has no tabs.
function target(request) {
    return tabOwners[request] || { popup: request, tab: opened(request, null).tab };
}

// A bar element was clicked: its popup opens, or closes if it was the open
// one. A popup with tabs opens on the element's tab; open on another tab, it
// switches to the element's and stays open.
function requested(open, request, window) {
    const wanted = target(request);
    if (isOpen(open, wanted.popup, window) && open.tab === wanted.tab)
        return none;
    return opened(wanted.popup, window, wanted.tab);
}

// A tab was chosen inside the open popup: it shows that tab. One that is no
// longer open changes nothing.
function tabChosen(open, popup, window, tab) {
    return isOpen(open, popup, window) ? opened(popup, window, tab) : open;
}

// A popup closed itself: a click outside it and its bar, another grab taking
// over, or its bar hiding. Only the open one counts; one that was already
// replaced changes nothing.
function closed(open, popup, window) {
    return isOpen(open, popup, window) ? none : open;
}

// The settings panel's name as a popup, inside a capsule (SettingsPlace.js).
var settings = "settings";

// A bar element that opens no popup was pressed (BarPopupCloser.qml): the
// open popup closes, ahead of the element's own click. The settings panel
// inside a capsule stays when it is the settings button ("arch"): its click
// closes it.
function pressedWithoutPopup(open, element) {
    return open.popup === settings && element === "arch" ? open : none;
}

// The bar IPC opens popups on: the focused monitor's, or the first shown bar
// when that monitor's bar is hidden; null when no bar is shown.
// `bars` is [{ window, monitor (its description), visible }].
function focusedBar(bars, focusedMonitor) {
    const shown = bars.filter(bar => bar.visible);
    const focused = shown.find(bar => bar.monitor === focusedMonitor);
    const bar = focused || shown[0];
    return bar ? bar.window : null;
}

// The bar IPC opens popups on (focusedBar), when it is a capsule; else null.
// A feature with a full-screen panel of its own, like the wallpaper picker,
// opens inside that capsule instead. `bars` are { window, monitor, visible,
// capsule }, as modules/Bar.qml lists them.
function focusedCapsule(bars, focusedMonitor) {
    const window = focusedBar(bars, focusedMonitor);
    const bar = bars.find(candidate => candidate.window === window);
    return bar && bar.capsule ? window : null;
}

// IPC toggles a popup (e.g. `notifications toggle`): it opens on the focused
// bar, or closes if it was open there. Its element missing from that bar is
// fine: the popup then opens at the bar's edge (PopupPlacement.js).
function toggledOnFocusedBar(open, popup, bars, focusedMonitor) {
    const window = focusedBar(bars, focusedMonitor);
    return window === null ? open : requested(open, popup, window);
}

// Opens a popup on the focused bar (e.g. quick settings' control center
// button); one already open there stays open.
function openedOnFocusedBar(open, popup, bars, focusedMonitor) {
    const window = focusedBar(bars, focusedMonitor);
    if (window === null || isOpen(open, popup, window))
        return open;
    return opened(popup, window);
}

// SUPER+C and SUPER+N move between the control center's stages. Each asks
// for its own stage (`preferred`: "expanded" for SUPER+C, "collapsed" for
// SUPER+N): closed (or open on another bar), the control center opens at it
// on the focused bar; open at the other stage, it switches to it; open at
// it, it closes. `stage` is the stage it is at now. With the control center
// plugin off (`controlsEnabled` false) it has no stages, so the shortcut just
// toggles it. Returns { open, stage }.
function controlCenterShortcut(open, stage, preferred, bars, focusedMonitor, controlsEnabled) {
    const window = focusedBar(bars, focusedMonitor);
    if (window === null)
        return { open: open, stage: stage };
    if (isOpen(open, Names.controlCenter.popup, window)) {
        const closes = stage === preferred || !controlsEnabled;
        return { open: closes ? none : open, stage: closes ? stage : preferred };
    }
    return { open: opened(Names.controlCenter.popup, window), stage: preferred };
}
