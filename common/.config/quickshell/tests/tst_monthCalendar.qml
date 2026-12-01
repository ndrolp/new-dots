import QtQuick
import QtTest
import "../components/panels/MonthCalendar.js" as MonthCalendar

// The clock popup's month calendar: six fixed weeks starting on the
// locale's first day of the week, the neighbouring months' days dimmed and
// today highlighted.
TestCase {
    name: "MonthCalendar"

    // Day indices as Qt's Locale.firstDayOfWeek and Date.getDay give them.
    readonly property int sunday: 0
    readonly property int monday: 1

    function dayNumbers(days) {
        return days.map(day => day.day);
    }

    function test_theCurrentMonthIsTodays() {
        compare(MonthCalendar.current(new Date(2026, 11, 1, 9, 30)), { year: 2026, month: 11 });
    }

    function test_theGridIsAlwaysSixWeeks() {
        const today = new Date(2026, 11, 1);
        for (const month of [0, 1, 5, 11]) {
            for (const first of [sunday, monday, 6])
                compare(MonthCalendar.days({ year: 2026, month: month }, first, today).length, 42,
                    month + "/" + first);
        }
    }

    // December 2026 starts on a Tuesday.
    function test_aMondayFirstWeekStartsOnTheMondayBefore() {
        const days = MonthCalendar.days({ year: 2026, month: 11 }, monday, new Date(2026, 11, 1));
        compare(dayNumbers(days.slice(0, 9)), [30, 1, 2, 3, 4, 5, 6, 7, 8]);
        compare(dayNumbers(days.slice(-11)), [31, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);
    }

    function test_aSundayFirstWeekStartsOnTheSundayBefore() {
        const days = MonthCalendar.days({ year: 2026, month: 11 }, sunday, new Date(2026, 11, 1));
        compare(dayNumbers(days.slice(0, 3)), [29, 30, 1]);
    }

    // February 2026 starts on a Sunday: a Sunday-first grid starts on the
    // 1st and ends with two weeks of March.
    function test_aMonthStartingOnTheFirstWeekdayStartsTheGrid() {
        const days = MonthCalendar.days({ year: 2026, month: 1 }, sunday, new Date(2026, 11, 1));
        compare(days[0].day, 1);
        verify(days[0].inMonth);
        compare(dayNumbers(days.slice(28)), [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14]);
    }

    function test_theNeighbouringMonthsDaysAreOutsideTheMonth() {
        const days = MonthCalendar.days({ year: 2026, month: 11 }, monday, new Date(2026, 11, 1));
        compare(days.map(day => day.inMonth).indexOf(true), 1);
        compare(days.filter(day => day.inMonth).length, 31);
        verify(!days[0].inMonth);
        verify(!days[32].inMonth);
        verify(days[31].inMonth);
    }

    function test_onlyTodayIsToday() {
        const days = MonthCalendar.days({ year: 2026, month: 11 }, monday, new Date(2026, 11, 17, 23, 59));
        const todays = days.filter(day => day.today);
        compare(todays.length, 1);
        compare(todays[0].day, 17);
        verify(todays[0].inMonth);
    }

    // Today shown as a neighbouring month's day is highlighted too.
    function test_todayInANeighbouringMonthsDaysIsToday() {
        const days = MonthCalendar.days({ year: 2026, month: 10 }, monday, new Date(2026, 11, 1));
        const todays = days.filter(day => day.today);
        compare(todays.length, 1);
        compare(todays[0].day, 1);
        verify(!todays[0].inMonth);
    }

    function test_noDayIsTodayInAnotherYearsMonth() {
        const days = MonthCalendar.days({ year: 2025, month: 11 }, monday, new Date(2026, 11, 1));
        compare(days.filter(day => day.today).length, 0);
    }

    function test_theWeekdaysStartOnTheFirstDayOfTheWeek() {
        compare(MonthCalendar.weekdays(monday), [1, 2, 3, 4, 5, 6, 0]);
        compare(MonthCalendar.weekdays(sunday), [0, 1, 2, 3, 4, 5, 6]);
        compare(MonthCalendar.weekdays(6), [6, 0, 1, 2, 3, 4, 5]);
    }

    function test_shiftingStepsOneMonthWithinAYear() {
        compare(MonthCalendar.shifted({ year: 2026, month: 5 }, 1), { year: 2026, month: 6 });
        compare(MonthCalendar.shifted({ year: 2026, month: 5 }, -1), { year: 2026, month: 4 });
    }

    function test_shiftingCrossesYearBoundaries() {
        compare(MonthCalendar.shifted({ year: 2026, month: 11 }, 1), { year: 2027, month: 0 });
        compare(MonthCalendar.shifted({ year: 2026, month: 0 }, -1), { year: 2025, month: 11 });
        compare(MonthCalendar.shifted({ year: 2026, month: 10 }, 14), { year: 2028, month: 0 });
        compare(MonthCalendar.shifted({ year: 2026, month: 1 }, -26), { year: 2023, month: 11 });
    }

    function test_theSameMonthIsTheSame() {
        verify(MonthCalendar.same({ year: 2026, month: 11 }, { year: 2026, month: 11 }));
        verify(!MonthCalendar.same({ year: 2026, month: 11 }, { year: 2025, month: 11 }));
        verify(!MonthCalendar.same({ year: 2026, month: 11 }, { year: 2026, month: 10 }));
    }
}
