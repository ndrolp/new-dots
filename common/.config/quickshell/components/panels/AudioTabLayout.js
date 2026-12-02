.pragma library

// How tall a tab of the audio popup grows before its list scrolls: pure
// logic, no Quickshell.

// The share of the screen height a tab of the audio popup grows up to.
const tallestShare = 0.6;

// The height of a tab's list (`contentHeight` tall) on a `screenHeight` tall
// screen, under the `pinnedHeight` of what stays above it (the popup's
// frame, the tab choice, the level): its own, or what is left of the tallest
// share of the screen, where it scrolls. Not cut before the screen is known.
function listHeight(contentHeight, screenHeight, pinnedHeight) {
    if (!(screenHeight > 0))
        return contentHeight;
    return Math.min(contentHeight, Math.max(0, screenHeight * tallestShare - pinnedHeight));
}
