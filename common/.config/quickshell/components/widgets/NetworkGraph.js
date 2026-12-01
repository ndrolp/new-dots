.pragma library

// The Network desktop widget's graph: the last minute of download and upload
// rates, scrolling in from the right.

// How many samples a graph keeps: one per SystemMonitor poll (2 s), so a minute.
var historyLength = 30;

// The smallest top of the graph's scale, in bytes per second, so an idle
// connection draws near-flat lines instead of noise blown up to full height.
var minimumPeak = 16 * 1024;

// `history` with `rate` added at its end, keeping at most `limit` samples.
function pushSample(history, rate, limit) {
    const next = (history || []).concat([Math.max(0, Number(rate) || 0)]);
    return next.slice(Math.max(0, next.length - limit));
}

// The top of the scale both lines share: the busiest sample of either, never
// below minimumPeak.
function peak(download, upload) {
    return Math.max(minimumPeak, Math.max.apply(null, (download || []).concat(upload || [])));
}

// The points of one line across a graph `width` x `height`, for a history of
// up to `limit` samples: the newest sample sits on the right edge, and a short
// history fills only the right part, as if it had just started scrolling in.
function points(history, limit, top, width, height) {
    if (!history || history.length === 0 || limit < 2)
        return [];
    const step = width / (limit - 1);
    const start = width - (history.length - 1) * step;
    return history.map((rate, index) => ({
        x: start + index * step,
        y: height - height * Math.min(1, rate / top)
    }));
}
