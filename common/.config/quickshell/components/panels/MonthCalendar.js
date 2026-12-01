.pragma library

// The clock popup's month calendar: which days its grid shows. A month is
// { year, month }, the month 0-based as Date takes it; days of the week are
// 0 (Sunday) to 6, as Date.getDay and Qt's Locale.firstDayOfWeek give them.

// The grid is always six weeks, so it keeps its height from month to month.
var weekCount = 6;

// The month `date` is in.
function current(date) {
    return { year: date.getFullYear(), month: date.getMonth() };
}

// The month `steps` months after `month` (before it when negative), across
// years as needed.
function shifted(month, steps) {
    const index = month.year * 12 + month.month + steps;
    const year = Math.floor(index / 12);
    return { year: year, month: index - year * 12 };
}

// Whether `a` and `b` are the same month.
function same(a, b) {
    return a.year === b.year && a.month === b.month;
}

// The days of the week in the grid's columns, starting on `firstDayOfWeek`.
function weekdays(firstDayOfWeek) {
    const days = [];
    for (let column = 0; column < 7; column++)
        days.push((firstDayOfWeek + column) % 7);
    return days;
}

// The grid's days, week by week: six weeks from the `firstDayOfWeek` on or
// before the month's 1st. Each is { day (of its own month), inMonth (false
// for the neighbouring months' days), today (it is `today`'s date) }.
function days(month, firstDayOfWeek, today) {
    const first = new Date(month.year, month.month, 1);
    const lead = (first.getDay() - firstDayOfWeek + 7) % 7;
    const result = [];
    for (let index = 0; index < weekCount * 7; index++) {
        // Built from the date's parts, so a daylight saving change never
        // shifts a day.
        const date = new Date(month.year, month.month, 1 - lead + index);
        result.push({
            day: date.getDate(),
            inMonth: date.getMonth() === month.month,
            today: date.getFullYear() === today.getFullYear() && date.getMonth() === today.getMonth()
                && date.getDate() === today.getDate()
        });
    }
    return result;
}
