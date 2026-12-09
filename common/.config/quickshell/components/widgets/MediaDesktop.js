.pragma library

// The Media desktop widget's seeking, as plain values so it can be tested
// without Quickshell. Where its window takes clicks is any interactive
// card's (DesktopWidgetsModel.inputRegions).

// How a seek to `target` seconds moves `player` ({ length,
// positionSupported }) from `current` seconds: to `position`, held within
// the track; a player that can't take a position may still seek by an
// offset (Mpris docs), `offset` seconds, else null.
function seek(target, player, current) {
    const position = Math.max(0, Math.min(player.length, target));
    return {
        position: position,
        offset: player.positionSupported ? null : position - current
    };
}

// The share of the track a press or drag at `x` along the progress line,
// `width` wide, seeks to: from 0 at its start to 1 at its end, held there
// past either end.
function seekFraction(x, width) {
    if (!(width > 0))
        return 0;
    return Math.max(0, Math.min(1, x / width));
}
