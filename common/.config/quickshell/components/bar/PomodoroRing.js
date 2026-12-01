.pragma library
.import "../../services/PomodoroPhases.js" as PomodoroPhases
.import "../Clamp.js" as Clamp

// The pomodoro's ring, inside a capsule (the ring view of
// components/panels/PomodoroTab.qml) and on its live element at rest: how
// much of it is drawn and in which colour. Each phase's colour and name come
// from its entry in PomodoroPhases.js.

// How much of the ring is drawn: the share of the phase still left, from 1
// when it starts to 0 when it ends. A phase shortened below the time left
// draws a full ring.
function fraction(remaining, total) {
    if (!(total > 0))
        return 0;
    return Clamp.unit(remaining / total);
}

// The phase's colour from the colorscheme's colours (Theme.qml): work is
// red, a break green.
function phaseColor(phase, colours) {
    return colours[PomodoroPhases.phase(phase).colour];
}

// The countdown's colour, on the pomodoro bar element and the clock popup's
// Pomodoro tab: green while it runs, muted (the subtext colour) while paused.
function countdownColor(running, colours) {
    return running ? colours.green : colours.textMuted;
}

// The phase's name, shown under the time left.
function phaseName(phase) {
    return PomodoroPhases.phase(phase).name;
}
