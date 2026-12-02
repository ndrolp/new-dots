.pragma library
.import "../bar/CapsuleMotion.js" as CapsuleMotion

// Switching tabs in a tabbed popup (TabbedPopupBody.qml, which the clock
// popup is built on): the tab switched from fades out and shrinks to 0.95
// while the popup resizes to the new tab, and the new one fades and grows in
// from 0.95 a third of the way through, as a capsule's contents crossfade
// (CapsuleContentTransition.qml runs it). Pure, no Quickshell.

// The tab a popup shows when tab `asked` is asked for: that one if `tabs`
// (its segmented choice's options, { label, value }) has it, its first tab
// otherwise, or "" without tabs.
function shownTab(asked, tabs) {
    if (tabs.some(tab => tab.value === asked))
        return asked;
    return tabs.length > 0 ? tabs[0].value : "";
}

// How tab `tab` looks, { visible, opacity, scale }, with `shownTab` the tab
// switched to and `previousTab` the one fading out (or null), from
// `crossfade`'s looks (CapsuleContentTransition's contentsOpacity and
// contentsScale for the new tab, outgoingOpacity and outgoingScale for the
// old). Any other tab isn't shown.
function tabLook(tab, shownTab, previousTab, crossfade) {
    if (tab === shownTab)
        return { visible: true, opacity: crossfade.contentsOpacity, scale: crossfade.contentsScale };
    if (tab === previousTab)
        return { visible: true, opacity: crossfade.outgoingOpacity, scale: crossfade.outgoingScale };
    return { visible: false, opacity: 0, scale: 1 };
}

// The motion the crossfade runs on (CapsuleContentTransition's `motion`):
// `motion` (Appearance.motion) with its capsule contents timings for a
// popup `inside` a capsule or not. Inside, the capsule's own: the new tab
// waits a third of the expanding spring. Attached or floating, it waits a
// third of the popup's own resize (`long`). While it doesn't `animate`
// (opening, the reveal covers it) every timing is 0, so it switches at once,
// as it does under Reduce motion.
function crossfadeMotion(motion, inside, animates) {
    const capsule = Object.assign({}, motion.capsule);
    if (!animates) {
        capsule.contentsOut = 0;
        capsule.contentsDelay = 0;
        capsule.contentsIn = 0;
    } else if (!inside) {
        capsule.contentsDelay = Math.round(motion.long / 3);
    }
    return Object.assign({}, motion, { capsule: capsule });
}

// How the popup resizes from the old tab's height `from` to the new one's
// `to`, { duration, easing, overshoot } for a NumberAnimation. Inside a
// capsule, on the capsule's spring (CapsuleMotion.spring), so the capsule
// round it moves as it always does; attached or floating, as the shell's
// sizes do (`long`, easing out). 0 ms under Reduce motion.
function resize(motion, inside, from, to) {
    if (inside)
        return CapsuleMotion.spring(motion, { width: 0, height: from }, { width: 0, height: to });
    return { duration: motion.long, easing: motion.easing, overshoot: 0 };
}
