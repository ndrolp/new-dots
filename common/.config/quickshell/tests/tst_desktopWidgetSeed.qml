import QtQuick
import QtTest
import "../config/SchemaMigrations.js" as SchemaMigrations

// A new desktop widget comes with a migration step that gives every monitor
// with saved desktop widgets the new one's settings, as they were when it
// came, so the files say what the monitor shows.
TestCase {
    name: "DesktopWidgetSeed"

    readonly property var monitors: ({
        assignments: {},
        displaySettings: {
            "DELL U2720Q": { barVisible: true, desktopWidgets: { order: ["media"], media: { enabled: true } } },
            "HP 24": { barVisible: true }
        }
    })

    function test_aMonitorWithSavedDesktopWidgetsGetsTheNewOnesSettings() {
        const step = SchemaMigrations.seedDesktopWidget("battery", { enabled: false, position: "top-right" });

        const migrated = step({ barProfiles: {} }, monitors);

        compare(migrated.monitors.displaySettings["DELL U2720Q"].desktopWidgets,
            { order: ["media"], media: { enabled: true }, battery: { enabled: false, position: "top-right" } });
        compare(migrated.appearance, { barProfiles: {} });
    }

    function test_aMonitorWithoutSavedDesktopWidgetsIsLeftToTheDefaults() {
        const step = SchemaMigrations.seedDesktopWidget("battery", { enabled: false, position: "top-right" });

        compare(step({}, monitors).monitors.displaySettings["HP 24"], { barVisible: true });
    }

    function test_settingsAlreadySavedAreKept() {
        const saved = { displaySettings: { "DELL U2720Q": { desktopWidgets: { battery: { enabled: true } } } } };
        const step = SchemaMigrations.seedDesktopWidget("battery", { enabled: false, position: "top-right" });

        compare(step({}, saved).monitors.displaySettings["DELL U2720Q"].desktopWidgets.battery,
            { enabled: true, position: "top-right" });
    }

    function test_theFilesItWasGivenAreNotChanged() {
        const step = SchemaMigrations.seedDesktopWidget("battery", { enabled: false, position: "top-right" });

        step({}, monitors);

        compare(monitors.displaySettings["DELL U2720Q"].desktopWidgets.battery, undefined);
    }
}
