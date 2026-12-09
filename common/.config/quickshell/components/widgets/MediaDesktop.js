.pragma library

// What makes the Media desktop widget interactive, as plain values so it can
// be tested without Quickshell.

// Where the desktop widgets' window takes clicks: one rectangle per card
// that has controls (`interactive`) and shows (`active`), in window
// coordinates, grown to whole pixels so it covers all of the card. Anywhere
// else clicks go through to the desktop.
function inputRegions(cards) {
    return (cards || [])
        .filter(card => card.interactive && card.active)
        .map(card => {
            const x = Math.floor(card.x);
            const y = Math.floor(card.y);
            return {
                x: x,
                y: y,
                width: Math.ceil(card.x + card.width) - x,
                height: Math.ceil(card.y + card.height) - y
            };
        });
}

// The share of the track a press or drag at `x` along the progress line,
// `width` wide, seeks to: from 0 at its start to 1 at its end, held there
// past either end.
function seekFraction(x, width) {
    if (!(width > 0))
        return 0;
    return Math.max(0, Math.min(1, x / width));
}
