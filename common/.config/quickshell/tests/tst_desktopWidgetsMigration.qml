import QtQuick
import QtTest
import "../config/SchemaMigrations.js" as SchemaMigrations
import "../config/DesktopWidgetsModel.js" as DesktopWidgetsModel

TestCase {
    name: "DesktopWidgetsMigration"

    readonly property string aoc: "AOC Q27G42XE 2S6S1HA031479"
    readonly property string philips: "Philips Consumer Electronics Company PHL 243V7 0x00009A4C"
    readonly property string samsung: "Samsung Display Corp. ATNA40HQ01-0"

    Fixtures {
        id: fixtures
    }

    function migrateFixtures(prepare) {
        const appearance = fixtures.read("appearance.json");
        const monitors = fixtures.read("monitors.json");
        if (prepare)
            prepare(appearance, monitors);
        return SchemaMigrations.migrate(appearance, monitors);
    }

    // What the real desktop showed: the live (top-level) values of the active
    // profile `minimal`.
    readonly property var liveDesktop: ({
        order: ["calendar", "media", "weather", "network", "system"],
        edgePadding: 28,
        backgroundClock: {
            enabled: true, position: "bottom-right", size: 96, opacity: 100,
            dateFormat: "full", calendarEnabled: true
        },
        media: { enabled: true, position: "bottom-left" },
        system: { enabled: true, position: "bottom-left" },
        calendar: { enabled: false, position: "top-left" },
        network: { enabled: true, position: "bottom-left" },
        weather: { enabled: false, position: "bottom-left", location: "Ourense, ES" },
        cava: {
            enabled: false, position: "bottom-center", width: 360, height: 80, barCount: 32,
            color: "white", shadow: true, mediaInfo: false, progress: "off", progressColor: "accent"
        },
        notifications: { enabled: false, position: "bottom-right" },
        disks: { enabled: false, position: "top-right" },
        battery: { enabled: false, position: "top-right" },
        worldClock: { enabled: false, position: "top-left", zones: [] }
    })

    function test_migrationMarksTheFilesWithTheSchemaVersion() {
        const migrated = migrateFixtures();

        compare(migrated.appearance.schemaVersion, SchemaMigrations.schemaVersion);
        verify(SchemaMigrations.schemaVersion >= 1);
    }

    function test_unassignedMonitorsKeepTheDesktopTheyShowed() {
        const migrated = migrateFixtures();
        const displaySettings = migrated.monitors.displaySettings;

        compare(displaySettings[aoc].desktopWidgets, liveDesktop);
        compare(displaySettings[philips].desktopWidgets, liveDesktop);
        compare(displaySettings[samsung].desktopWidgets, liveDesktop);
    }

    // Files saved at schema version 24, before the Disks widget came: each
    // monitor with saved desktop widgets gets it off at top-right, and keeps
    // what it already had of it.
    function test_monitorsSavedBeforeTheDisksWidgetGetItOffAtTopRight() {
        const current = migrateFixtures();
        const displaySettings = current.monitors.displaySettings;
        delete displaySettings[aoc].desktopWidgets.disks;
        delete displaySettings[philips].desktopWidgets.disks;
        displaySettings[samsung].desktopWidgets.disks = { enabled: true };
        current.appearance.schemaVersion = 24;

        const migrated = SchemaMigrations.migrate(current.appearance, current.monitors).monitors.displaySettings;

        compare(migrated[aoc].desktopWidgets.disks, { enabled: false, position: "top-right" });
        compare(migrated[philips].desktopWidgets.disks, { enabled: false, position: "top-right" });
        compare(migrated[samsung].desktopWidgets.disks, { enabled: true, position: "top-right" });
    }

    function test_monitorsKeepTheirOtherDisplaySettings() {
        const migrated = migrateFixtures();

        compare(migrated.monitors.displaySettings[philips].barVisible, true);
        compare(migrated.monitors.assignments, fixtures.read("monitors.json").assignments);
    }

    function test_aMonitorReceivesTheDesktopOfItsAssignedProfile() {
        const migrated = migrateFixtures((appearance, monitors) => {
            monitors.displaySettings[aoc] = { barVisible: true, barProfile: "media" };
        });
        const desktop = migrated.monitors.displaySettings[aoc].desktopWidgets;

        compare(desktop.backgroundClock.enabled, false);
        compare(desktop.weather.enabled, true);
        compare(migrated.monitors.displaySettings[aoc].barProfile, "media");
        compare(migrated.monitors.displaySettings[philips].desktopWidgets, liveDesktop);
    }

    function test_liveValuesOfTheActiveProfileWinOverItsSavedCopy() {
        const migrated = migrateFixtures((appearance, monitors) => {
            appearance.desktopCalendarEnabled = true;
            monitors.displaySettings[aoc] = { barProfile: "minimal" };
        });

        compare(migrated.monitors.displaySettings[aoc].desktopWidgets.calendar.enabled, true);
        compare(migrated.monitors.displaySettings[samsung].desktopWidgets.calendar.enabled, true);
    }

    function test_monitorsSharingAProfileGetTheirOwnCopy() {
        const migrated = migrateFixtures((appearance, monitors) => {
            monitors.displaySettings[aoc] = { barProfile: "work" };
            monitors.displaySettings[samsung] = { barProfile: "work" };
        });
        const displaySettings = migrated.monitors.displaySettings;

        displaySettings[aoc].desktopWidgets.media.enabled = false;

        compare(displaySettings[samsung].desktopWidgets.media.enabled, true);
    }

    function test_aMonitorThatHidTheBackgroundClockKeepsItHidden() {
        const migrated = migrateFixtures((appearance, monitors) => {
            monitors.displaySettings[philips].backgroundClockVisible = false;
        });
        const philipsSettings = migrated.monitors.displaySettings[philips];

        compare(philipsSettings.desktopWidgets.backgroundClock.enabled, false);
        verify(!("backgroundClockVisible" in philipsSettings));
        compare(migrated.monitors.displaySettings[samsung].desktopWidgets.backgroundClock.enabled, true);
    }

    function test_barProfilesNoLongerHoldDesktopOrNotificationSettings() {
        const migrated = migrateFixtures();
        const names = ["minimal", "media", "presentation", "work"];

        compare(Object.keys(migrated.appearance.barProfiles).sort(), names.sort());

        for (let index = 0; index < names.length; index++) {
            const profile = migrated.appearance.barProfiles[names[index]];

            for (const key in profile) {
                verify(key.indexOf("backgroundClock") !== 0, names[index] + "." + key);
                verify(key.indexOf("desktop") !== 0, names[index] + "." + key);
                verify(key !== "notificationPopupLocation", names[index] + "." + key);
            }
        }
    }

    function test_barProfilesKeepEverythingAboutTheBar() {
        const original = fixtures.read("appearance.json");
        const migrated = migrateFixtures();

        compare(migrated.appearance.barProfiles.media.barHeight, 34);
        compare(migrated.appearance.barProfiles.media.groupRadius,
            original.barProfiles.media.statusIslandRadius);
        // "work" saved no opacity: it keeps the one its monitors drew.
        compare(migrated.appearance.barProfiles.work.barOpacity, original.barOpacity);
    }

    function test_theNotificationPopupLocationBecomesGlobal() {
        const migrated = migrateFixtures();

        compare(migrated.appearance.notificationPopupLocation, "top-right");
        verify(!("backgroundClockEnabled" in migrated.appearance));
        verify(!("desktopWidgetOrder" in migrated.appearance));
    }

    function test_migrationAlsoConvertsTheBarElements() {
        const migrated = migrateFixtures();

        verify(migrated.appearance.barProfiles.media.barElements !== undefined);
        verify(!("statusModuleOrder" in migrated.appearance.barProfiles.media));
    }

    function test_migrationDoesNotChangeItsInput() {
        const appearance = fixtures.read("appearance.json");
        const monitors = fixtures.read("monitors.json");

        SchemaMigrations.migrate(appearance, monitors);

        compare(appearance, fixtures.read("appearance.json"));
        compare(monitors, fixtures.read("monitors.json"));
    }

    function test_aMigratedFileDoesNotChangeWhenLoadedAgain() {
        const once = migrateFixtures();
        const onceCopy = JSON.parse(JSON.stringify(once));

        const twice = SchemaMigrations.migrate(once.appearance, once.monitors);

        compare(twice, onceCopy);
        verify(!SchemaMigrations.needsMigration(once.appearance));
        verify(SchemaMigrations.needsMigration(fixtures.read("appearance.json")));
    }

    function test_changingTheBarProfileDoesNotTouchDesktopWidgets() {
        const migrated = migrateFixtures();

        const media = migrated.appearance.barProfiles.media;

        verify(!("backgroundClockEnabled" in media));
        verify(!("desktopWeatherEnabled" in media));
        verify(!("notificationPopupLocation" in media));
    }

    function test_aMonitorWithoutSettingsUsesTheBuiltInDesktop() {
        const displaySettings = migrateFixtures().monitors.displaySettings;
        displaySettings["default"] = { desktopWidgets: { media: { enabled: true } } };

        compare(DesktopWidgetsModel.desktopWidgetsFor(displaySettings, "HDMI-9").media.enabled, false);
        compare(DesktopWidgetsModel.desktopWidgetsFor({}, "HDMI-9").backgroundClock.enabled, true);
    }

    function test_editingADesktopWidgetOnlyChangesThatMonitor() {
        const displaySettings = migrateFixtures().monitors.displaySettings;

        const updated = DesktopWidgetsModel.setDesktopWidgetSetting(
            displaySettings, philips, "backgroundClock", "enabled", false);

        compare(updated[philips].desktopWidgets.backgroundClock.enabled, false);
        compare(updated[philips].barVisible, true);
        compare(updated[aoc].desktopWidgets.backgroundClock.enabled, true);
        compare(displaySettings[philips].desktopWidgets.backgroundClock.enabled, true);
    }

    function test_reorderingDesktopWidgetsOnlyChangesThatMonitor() {
        const displaySettings = migrateFixtures().monitors.displaySettings;

        const updated = DesktopWidgetsModel.moveDesktopWidget(displaySettings, aoc, "media", -1);

        compare(DesktopWidgetsModel.desktopWidgetOrder(updated[aoc].desktopWidgets),
            ["media", "calendar", "weather", "network", "system", "cava", "notifications", "disks",
                "battery", "worldClock"]);
        compare(updated[samsung].desktopWidgets.order, liveDesktop.order);
        compare(DesktopWidgetsModel.moveDesktopWidget(updated, aoc, "media", -1), updated);
    }

    function test_editingAMonitorWithoutSettingsStartsFromTheBuiltInDesktop() {
        const displaySettings = migrateFixtures().monitors.displaySettings;

        const updated = DesktopWidgetsModel.setDesktopWidgetSetting(
            displaySettings, "HDMI-9", "weather", "location", "Vigo, ES");

        compare(updated["HDMI-9"].desktopWidgets.weather.location, "Vigo, ES");
        compare(updated["HDMI-9"].desktopWidgets.media, { enabled: false, position: "bottom-left" });
        compare(updated[aoc].desktopWidgets.weather.location, "Ourense, ES");
    }

    function test_aMonitorWithoutCavaSettingsGetsTheCavaWidgetOff() {
        const cava = DesktopWidgetsModel.desktopWidgetsFor({}, "HDMI-9").cava;

        compare(cava, {
            enabled: false, position: "bottom-center", width: 360, height: 80, barCount: 32,
            color: "white", shadow: true, mediaInfo: false, progress: "off", progressColor: "accent"
        });
    }

    // Saved monitors get the World clock off, at the top left, with no zones,
    // and keep whatever they already saved of it.
    function test_migrationGivesEachSavedMonitorTheWorldClockOff() {
        const migrated = migrateFixtures((appearance, monitors) => {
            monitors.displaySettings[aoc] = { barProfile: "minimal" };
        });
        const displaySettings = migrated.monitors.displaySettings;

        for (const monitor of [aoc, philips, samsung])
            compare(displaySettings[monitor].desktopWidgets.worldClock,
                { enabled: false, position: "top-left", zones: [] });
        compare(DesktopWidgetsModel.desktopWidgetsFor({}, "HDMI-9").worldClock,
            { enabled: false, position: "top-left", zones: [] });
    }

    function test_theCavaWidgetCanBeWhiteOrAnyThemeColor() {
        compare(DesktopWidgetsModel.cavaColors,
            ["white", "accent", "blue", "green", "yellow", "orange", "red", "purple", "text"]);
    }

    function test_theCavaProgressIsOffALineOrTheBars() {
        compare(DesktopWidgetsModel.cavaProgressStyles, ["off", "line", "bars"]);
    }

    function test_theCavaWidgetGrowsBelowItsBarsForTheLineAndTheMediaInfo() {
        const cava = DesktopWidgetsModel.desktopWidgetsFor({}, "HDMI-9").cava;
        const cover = DesktopWidgetsModel.cavaCoverSize(13);

        compare(cover, 73);
        compare(DesktopWidgetsModel.cavaExtraHeight(cava, 13), 0);
        compare(DesktopWidgetsModel.cavaExtraHeight(Object.assign({}, cava, { progress: "bars" }), 13), 0);
        compare(DesktopWidgetsModel.cavaExtraHeight(Object.assign({}, cava, { progress: "line" }), 13), 11);
        compare(DesktopWidgetsModel.cavaExtraHeight(Object.assign({}, cava, { mediaInfo: true }), 13), 10 + cover);
        compare(DesktopWidgetsModel.cavaExtraHeight(
            Object.assign({}, cava, { mediaInfo: true, progress: "line" }), 13), 21 + cover);
    }

    // The schema version of files saved before the Battery desktop widget came
    // (its step's index in SchemaMigrations.migrationSteps).
    readonly property int beforeBattery: 25

    function test_monitorsSavedBeforeTheBatteryWidgetGetItOffAtTopRight() {
        const saved = migrateFixtures();
        const displaySettings = saved.monitors.displaySettings;
        for (const monitorName in displaySettings)
            delete displaySettings[monitorName].desktopWidgets.battery;
        displaySettings[aoc].desktopWidgets.battery = { enabled: true };
        saved.appearance.schemaVersion = beforeBattery;

        const migrated = SchemaMigrations.migrate(saved.appearance, saved.monitors).monitors.displaySettings;

        compare(migrated[philips].desktopWidgets.battery, { enabled: false, position: "top-right" });
        compare(migrated[samsung].desktopWidgets.battery, { enabled: false, position: "top-right" });
        compare(migrated[aoc].desktopWidgets.battery, { enabled: true, position: "top-right" });
        compare(migrated[philips].desktopWidgets.order, liveDesktop.order);
    }

    // Files saved at schema version 23, before the Notifications widget came:
    // each monitor with saved desktop widgets gets it off at bottom-right, and
    // keeps what it already had of it.
    function test_monitorsSavedBeforeTheNotificationsWidgetGetItOffAtBottomRight() {
        const saved = migrateFixtures();
        const displaySettings = saved.monitors.displaySettings;
        delete displaySettings[aoc].desktopWidgets.notifications;
        delete displaySettings[philips].desktopWidgets.notifications;
        displaySettings[samsung].desktopWidgets.notifications = { enabled: true };
        saved.appearance.schemaVersion = 23;

        const migrated = SchemaMigrations.migrate(saved.appearance, saved.monitors).monitors.displaySettings;

        compare(migrated[aoc].desktopWidgets.notifications, { enabled: false, position: "bottom-right" });
        compare(migrated[philips].desktopWidgets.notifications, { enabled: false, position: "bottom-right" });
        compare(migrated[samsung].desktopWidgets.notifications, { enabled: true, position: "bottom-right" });
    }

    function test_theCoverGrowsWithTheTextSize() {
        verify(DesktopWidgetsModel.cavaCoverSize(16) > DesktopWidgetsModel.cavaCoverSize(13));
    }
}
