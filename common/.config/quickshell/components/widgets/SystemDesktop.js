.pragma library

// What the System desktop widget shows of the system monitor. Pure, no
// Quickshell: the widget picks its colours by these.

// How busy a metric is, from 0 to 1: "ok", "busy" from three quarters, "high"
// from nine tenths. The widget draws a metric in its own colour while ok, in
// yellow while busy and in red while high.
function level(fraction) {
    if (fraction >= 0.9)
        return "high";
    if (fraction >= 0.75)
        return "busy";
    return "ok";
}

// A theme colour for `fraction` of a metric whose own colour is `base`.
function levelColor(fraction, base, theme) {
    const at = level(fraction);
    return at === "high" ? theme.red : at === "busy" ? theme.yellow : base;
}

// The scale a CPU temperature is read on: 30 °C is cool, 95 °C as hot as it gets.
const coolCelsius = 30;
const hotCelsius = 95;

// How hot `celsius` is on that scale, from 0 to 1.
function temperatureFraction(celsius) {
    return Math.max(0, Math.min(1, (celsius - coolCelsius) / (hotCelsius - coolCelsius)));
}

// "7.2 / 31.0 GiB".
function gibText(used, total) {
    return used.toFixed(1) + " / " + total.toFixed(1) + " GiB";
}

// The 1-minute load as a share of the CPU's cores, "load 0.52 · 7%", or the
// load alone while the core count is unknown. `loadAverage` is the system
// monitor's "1m / 5m / 15m".
function loadText(loadAverage, cores) {
    const oneMinute = Number(String(loadAverage).split("/")[0]);
    if (!isFinite(oneMinute))
        return "";
    if (!(cores > 0))
        return "load " + oneMinute.toFixed(2);
    return "load " + oneMinute.toFixed(2) + " · " + Math.round(oneMinute / cores * 100) + "%";
}

// The swap in use, "swap 1.2 GiB", or nothing while none is.
function swapText(used, total) {
    return total > 0 && used >= 0.05 ? "swap " + used.toFixed(1) + " GiB" : "";
}
