.pragma library
.import "BarProfileModel.js" as BarProfileModel
.import "DesktopWidgetsModel.js" as DesktopWidgetsModel
.import "ControlCenterTiles.js" as ControlCenterTiles

// Schema migrations of appearance.json and monitors.json: pure functions over
// the stored state, no Quickshell.

const cloneValue = BarProfileModel.cloneValue;
const zoneNames = BarProfileModel.zoneNames;
const defaultBarProfile = BarProfileModel.defaultBarProfile;
const completeDesktopWidgets = DesktopWidgetsModel.completeDesktopWidgets;

// Legacy bar profiles: fixed order of the former "structural" elements and the
// default order of the former status modules.
const legacyStructuralOrder = ["arch", "system", "currentApp", "workspaces"];
const legacyStructuralPlacement = {
    "arch": "left", "system": "left", "currentApp": "left", "workspaces": "center"
};
const legacyStatusElementOrder = [
    "notifications", "recording", "media", "audio", "bluetooth", "tray", "network",
    "battery", "clock"
];
const legacyElementKeys = [
    "statusModuleOrder", "statusModuleEnabled", "statusModulePlacement",
    "barElementEnabled", "barElementPlacement"
];

function legacyStatusElementSequence(savedOrder) {
    const order = [];

    for (const element of savedOrder || []) {
        if (legacyStatusElementOrder.indexOf(element) !== -1 && order.indexOf(element) === -1)
            order.push(element);
    }

    for (const element of legacyStatusElementOrder) {
        if (order.indexOf(element) === -1)
            order.push(element);
    }

    return order;
}

// Bar elements equivalent to a legacy bar profile: in each zone the structural
// elements come first in their fixed order, then the status modules in
// their saved order, as the bar used to draw them.
function migrateBarElements(profile) {
    const barElements = { left: [], center: [], right: [] };
    const structuralEnabled = profile.barElementEnabled || {};
    const structuralPlacement = profile.barElementPlacement || {};
    const statusEnabled = profile.statusModuleEnabled || {};
    const statusPlacement = profile.statusModulePlacement || {};

    for (const element of legacyStructuralOrder) {
        const zoneName = structuralPlacement[element] || legacyStructuralPlacement[element];
        barElements[zoneName].push({
            id: element === "system" ? "systemMonitor" : element,
            enabled: structuralEnabled[element] !== false
        });
    }

    for (const element of legacyStatusElementSequence(profile.statusModuleOrder)) {
        barElements[statusPlacement[element] || "right"].push({
            id: element,
            enabled: statusEnabled[element] !== false
        });
    }

    return barElements;
}

function migrateProfileElements(profile) {
    if (profile.barElements !== undefined)
        return profile;

    const migrated = cloneValue(profile);
    migrated.barElements = migrateBarElements(profile);
    for (const key of legacyElementKeys)
        delete migrated[key];
    return migrated;
}

// Migration step: the live bar and every saved profile replace the legacy
// structural/status-module keys with `barElements`. Self-contained so it can
// be chained with other migration steps; already migrated profiles are kept.
function migrateElementOrder(state) {
    const migrated = migrateProfileElements(state);
    const profiles = {};

    for (const profileName in state.barProfiles || {})
        profiles[profileName] = migrateProfileElements(state.barProfiles[profileName]);

    if (state.barProfiles !== undefined)
        migrated.barProfiles = profiles;
    return migrated;
}

const legacyGroupKeys = ["statusIsland", "statusIslandRadius", "statusModuleGroups"];

function hasLegacyGroups(profile) {
    return legacyGroupKeys.some(key => profile[key] !== undefined);
}

// A former status island packed every zone, left to right, into one centered
// surface: the same as a center zone holding all elements in one group.
function centerGroupElements(barElements) {
    const center = [].concat(barElements.left, barElements.center, barElements.right);

    return {
        left: [],
        center: center.map((element, index) => index > 0
            ? Object.assign({}, element, { joinPrevious: true }) : element),
        right: []
    };
}

// Numbered groups: an element joins the previous enabled element of its zone
// when both had the same group number.
function numberedGroupElements(barElements, numberedGroups) {
    const updated = {};

    for (const zoneName of zoneNames) {
        let previousGroup = 0;
        updated[zoneName] = (barElements[zoneName] || []).map(element => {
            const copy = Object.assign({}, element);
            const group = numberedGroups[element.id] || 0;

            delete copy.joinPrevious;
            if (element.enabled === false)
                return copy;
            if (group !== 0 && group === previousGroup)
                copy.joinPrevious = true;
            previousGroup = group;
            return copy;
        });
    }

    return updated;
}

function migrateProfileGroups(profile) {
    if (!hasLegacyGroups(profile) || profile.barElements === undefined)
        return cloneValue(profile);

    const migrated = cloneValue(profile);
    migrated.barElements = numberedGroupElements(migrated.barElements,
        profile.statusModuleGroups || {});

    if (profile.statusIsland) {
        migrated.barElements = centerGroupElements(migrated.barElements);
        migrated.groupRadius = profile.statusIslandRadius !== undefined
            ? profile.statusIslandRadius : 12;
        migrated.barTransparent = true;
        migrated.transparentBarSlanted = false;
    } else if (profile.radius !== undefined) {
        // Numbered groups were drawn with the corner radius.
        migrated.groupRadius = profile.radius;
    }

    for (const key of legacyGroupKeys)
        delete migrated[key];
    return migrated;
}

// Migration step, chained after migrateElementOrder: numbered groups become
// "join previous" and an active status island becomes a group filling the
// center zone, for the live bar and every saved profile. Already migrated
// profiles are kept.
function migrateGroups(state) {
    const profiles = state.barProfiles;
    const live = Object.assign({}, state);
    delete live.barProfiles;

    const migrated = migrateProfileGroups(live);
    if (profiles !== undefined) {
        migrated.barProfiles = {};
        for (const profileName in profiles)
            migrated.barProfiles[profileName] = migrateProfileGroups(profiles[profileName]);
    }
    return migrated;
}

// Schema migration. appearance.json carries `schemaVersion`; each step turns
// version N-1 into N over both files and returns new state (no mutation).

// Old flat appearance keys of the desktop, by desktop widget and option.
const legacyDesktopKeys = {
    backgroundClock: {
        enabled: "backgroundClockEnabled", position: "backgroundClockPosition",
        size: "backgroundClockSize", opacity: "backgroundClockOpacity",
        dateFormat: "backgroundClockDateFormat",
        calendarEnabled: "backgroundClockCalendarEnabled"
    },
    media: { enabled: "desktopMediaEnabled", position: "desktopMediaPosition" },
    system: { enabled: "desktopSystemEnabled", position: "desktopSystemPosition" },
    calendar: { enabled: "desktopCalendarEnabled", position: "desktopCalendarPosition" },
    network: { enabled: "desktopNetworkEnabled", position: "desktopNetworkPosition" },
    weather: {
        enabled: "desktopWeatherEnabled", position: "desktopWeatherPosition",
        location: "desktopWeatherLocation"
    }
};

function isLegacyDesktopKey(key) {
    return key.indexOf("backgroundClock") === 0 || key.indexOf("desktop") === 0;
}

// Desktop widgets read from old flat keys: `primary` first, then `fallback`.
function legacyDesktopWidgets(primary, fallback) {
    function read(key) {
        if (primary && primary[key] !== undefined)
            return primary[key];
        return fallback ? fallback[key] : undefined;
    }

    const widgets = {};
    const order = read("desktopWidgetOrder");
    if (order !== undefined)
        widgets.order = order;

    for (const widget in legacyDesktopKeys) {
        widgets[widget] = {};
        for (const option in legacyDesktopKeys[widget]) {
            const value = read(legacyDesktopKeys[widget][option]);
            if (value !== undefined)
                widgets[widget][option] = value;
        }
    }

    return completeDesktopWidgets(widgets);
}

// Step 1: desktop widgets (incl. background clock) leave the bar profiles and
// move to each monitor; the notification popup location becomes global.
function migrateDesktopWidgetsPerMonitor(appearance, monitors) {
    const active = appearance.activeBarProfile;
    const profiles = appearance.barProfiles || {};
    const displaySettings = cloneValue(monitors.displaySettings) || {};
    const names = Object.keys(displaySettings);
    const assignmentNames = Object.keys(monitors.assignments || {});

    for (let index = 0; index < assignmentNames.length; index++) {
        if (names.indexOf(assignmentNames[index]) === -1)
            names.push(assignmentNames[index]);
    }

    for (let index = 0; index < names.length; index++) {
        const name = names[index];
        const monitorSettings = displaySettings[name] || {};
        const profileName = monitorSettings.barProfile || active;
        const profile = profiles[profileName];
        // The active profile is what was on screen: its live values win.
        const widgets = profileName === active || !profile
            ? legacyDesktopWidgets(appearance, profile)
            : legacyDesktopWidgets(profile, appearance);

        if (monitorSettings.backgroundClockVisible === false)
            widgets.backgroundClock.enabled = false;
        delete monitorSettings.backgroundClockVisible;

        monitorSettings.desktopWidgets = widgets;
        displaySettings[name] = monitorSettings;
    }

    const migratedAppearance = {};
    for (const key in appearance) {
        if (!isLegacyDesktopKey(key))
            migratedAppearance[key] = cloneValue(appearance[key]);
    }

    const migratedProfiles = {};
    for (const profileName in profiles) {
        const profile = {};
        for (const key in profiles[profileName]) {
            if (!isLegacyDesktopKey(key) && key !== "notificationPopupLocation")
                profile[key] = cloneValue(profiles[profileName][key]);
        }
        migratedProfiles[profileName] = profile;
    }
    migratedAppearance.barProfiles = migratedProfiles;

    const migratedMonitors = cloneValue(monitors) || {};
    migratedMonitors.displaySettings = displaySettings;

    return { appearance: migratedAppearance, monitors: migratedMonitors };
}

// Step 2: bar elements replace the legacy structural/status-module keys.
function migrateBarElementOrder(appearance, monitors) {
    return { appearance: migrateElementOrder(appearance), monitors: monitors };
}

// Step 3: no global active profile. Every monitor (and the "default" entry)
// without a bar profile gets the one that was active, explicitly; the active
// profile becomes the profile the panel edits.
function assignActiveProfileToMonitors(appearance, monitors) {
    const active = appearance.activeBarProfile || defaultBarProfile;
    const displaySettings = cloneValue(monitors.displaySettings) || {};
    const names = Object.keys(displaySettings)
        .concat(Object.keys(monitors.assignments || {}), ["default"]);

    for (let index = 0; index < names.length; index++) {
        const monitorSettings = displaySettings[names[index]] || {};
        if (!monitorSettings.barProfile)
            monitorSettings.barProfile = active;
        displaySettings[names[index]] = monitorSettings;
    }

    const migratedAppearance = cloneValue(appearance);
    delete migratedAppearance.activeBarProfile;
    if (!migratedAppearance.editingBarProfile)
        migratedAppearance.editingBarProfile = active;

    const migratedMonitors = cloneValue(monitors) || {};
    migratedMonitors.displaySettings = displaySettings;

    return { appearance: migratedAppearance, monitors: migratedMonitors };
}

// Step 4: numbered groups and the status island become "join previous" groups.
function migrateBarGroups(appearance, monitors) {
    return { appearance: migrateGroups(appearance), monitors: monitors };
}

// Step 5: density presets are only a shortcut; the stored preset goes away
// from the live settings and every profile.
function dropDensityPreset(appearance, monitors) {
    const migrated = cloneValue(appearance);
    delete migrated.densityPreset;
    for (const profileName in migrated.barProfiles || {})
        delete migrated.barProfiles[profileName].densityPreset;

    return { appearance: migrated, monitors: monitors };
}

// The settings a bar profile stored up to schema version 5; until then the
// top level of appearance.json also held them, as the live settings of the
// edited profile.
const version5ProfileKeys = [
    "barHeight", "horizontalPadding", "spacing", "radius",
    "workspaceButtonSize", "textSize", "archButtonHorizontalPadding",
    "activeWorkspaceHorizontalPadding", "pillVerticalPadding", "workspacePadding",
    "structuralVerticalPadding", "workspaceGlyphsEnabled", "hideEmptyWorkspaces",
    "workspaceAppCountVisible", "workspaceGlyphs", "pillsTransparent",
    "transparentBarTopMargin", "transparentBarSlanted", "groupRadius", "barTransparent",
    "barTransparentBorder", "barOpacity", "barElements", "notificationBadgeVisible",
    "mediaTitleVisible", "audioMeterVisible", "batteryPercentageVisible"
];

// Step 6: pending changes live in memory, so the file keeps only the saved
// profiles and the global settings. The top-level values were what the edited
// (formerly active) profile showed: they win over its saved copy. Other
// profiles keep their saved values and take the top-level ones only for
// settings they did not save, which their monitors drew from the top level.
function foldLiveSettingsIntoProfiles(appearance, monitors) {
    const edited = appearance.editingBarProfile || defaultBarProfile;
    const migrated = cloneValue(appearance);
    const profiles = migrated.barProfiles || {};

    if (!profiles[edited])
        profiles[edited] = {};

    for (const key of version5ProfileKeys) {
        if (appearance[key] === undefined)
            continue;
        for (const profileName in profiles) {
            if (profileName === edited || profiles[profileName][key] === undefined)
                profiles[profileName][key] = cloneValue(appearance[key]);
        }
        delete migrated[key];
    }

    migrated.barProfiles = profiles;
    delete migrated.editingBarProfile;
    return { appearance: migrated, monitors: monitors };
}

// Step 7: every monitor has its own explicit entry; the "default" entry that
// stood in for monitors without one goes away. Monitors only known by their
// workspace range take what the default entry gave them.
function explicitMonitorEntries(appearance, monitors) {
    const migrated = cloneValue(monitors) || {};
    const displaySettings = migrated.displaySettings || {};
    const defaults = displaySettings["default"] || {};
    const names = Object.keys(displaySettings).concat(Object.keys(migrated.assignments || {}))
        .filter((name, index, all) => name !== "default" && all.indexOf(name) === index);

    for (const name of names) {
        const monitorSettings = displaySettings[name] || {};
        if (monitorSettings.barVisible === undefined)
            monitorSettings.barVisible = defaults.barVisible !== false;
        if (!monitorSettings.barProfile)
            monitorSettings.barProfile = defaults.barProfile
                || BarProfileModel.defaultProfileName(appearance.barProfiles);
        if (monitorSettings.desktopWidgets === undefined && defaults.desktopWidgets !== undefined)
            monitorSettings.desktopWidgets = cloneValue(defaults.desktopWidgets);
        displaySettings[name] = monitorSettings;
    }

    delete displaySettings["default"];
    migrated.displaySettings = displaySettings;
    return { appearance: appearance, monitors: migrated };
}

// Former flat profile settings that are options of one bar element:
// key -> [element id, option...], named as the options are now: media's title
// and the battery's percentage became Show text, on the bar and at rest
// (see step 18).
const legacyElementOptionKeys = {
    "workspaceGlyphsEnabled": ["workspaces", "glyphsEnabled"],
    "workspaceGlyphs": ["workspaces", "glyphs"],
    "hideEmptyWorkspaces": ["workspaces", "hideEmpty"],
    "workspaceAppCountVisible": ["workspaces", "appCountVisible"],
    "notificationBadgeVisible": ["notifications", "badgeVisible"],
    "mediaTitleVisible": ["media", "textVisible", "restTextVisible"],
    "audioMeterVisible": ["audio", "meterVisible"],
    "batteryPercentageVisible": ["battery", "textVisible", "restTextVisible"]
};

// Step 8: each bar element keeps its own options in `barElements` instead of
// flat profile settings.
function moveOptionsOntoElements(appearance, monitors) {
    const migrated = cloneValue(appearance);

    for (const profileName in migrated.barProfiles || {}) {
        const profile = migrated.barProfiles[profileName];
        let barElements = profile.barElements || {};

        for (const key in legacyElementOptionKeys) {
            if (profile[key] === undefined)
                continue;
            const target = legacyElementOptionKeys[key];
            for (const option of target.slice(1))
                barElements = BarProfileModel.setElementOption(barElements, target[0], option,
                    profile[key]);
            delete profile[key];
        }

        if (profile.barElements !== undefined)
            profile.barElements = barElements;
    }

    return { appearance: migrated, monitors: monitors };
}

// Step 9: bar elements are all of one type, so the vertical padding of the
// former "structural" elements becomes the vertical padding of every element.
function renameElementVerticalPadding(appearance, monitors) {
    const migrated = cloneValue(appearance);

    for (const profileName in migrated.barProfiles || {}) {
        const profile = migrated.barProfiles[profileName];
        if (profile.structuralVerticalPadding === undefined)
            continue;
        profile.elementVerticalPadding = profile.structuralVerticalPadding;
        delete profile.structuralVerticalPadding;
    }

    return { appearance: migrated, monitors: monitors };
}

// Step 10: the control center's tiles become one global list, seeded with
// the order it showed before: the quick tiles first, every tile shown.
function seedControlCenterTiles(appearance, monitors) {
    const migrated = cloneValue(appearance);
    if (migrated.controlCenterTiles === undefined)
        migrated.controlCenterTiles = ControlCenterTiles.defaultTiles();

    return { appearance: migrated, monitors: monitors };
}

// Step 11: the workspaces element gets a radius of its own, starting as the
// one it followed.
function seedWorkspaceRadius(appearance, monitors) {
    const migrated = cloneValue(appearance);
    for (const profileName in migrated.barProfiles || {}) {
        const profile = migrated.barProfiles[profileName];
        if (profile.barElements === undefined || profile.radius === undefined)
            continue;
        profile.barElements = BarProfileModel.setElementOption(profile.barElements, "workspaces",
            "radius", profile.radius);
    }

    return { appearance: migrated, monitors: monitors };
}

// Step 12: the transparent bar's border splits into three borders: the bar
// border, which every bar style draws, and the element and group borders,
// which take over what it outlined. All three start as it was.
function splitBarBorder(appearance, monitors) {
    const migrated = cloneValue(appearance);
    for (const profileName in migrated.barProfiles || {}) {
        const profile = migrated.barProfiles[profileName];
        if (profile.barTransparentBorder === undefined)
            continue;
        profile.barBorder = profile.barTransparentBorder;
        profile.elementBorder = profile.barTransparentBorder;
        profile.groupBorder = profile.barTransparentBorder;
        delete profile.barTransparentBorder;
    }

    return { appearance: migrated, monitors: monitors };
}

// Step 13: the workspaces element gets a vertical padding of its own, starting
// as the one it followed: the bar's vertical padding on an opaque bar, and its
// pill's (2px more than the pill vertical padding) on a transparent one.
function seedWorkspaceVerticalPadding(appearance, monitors) {
    const migrated = cloneValue(appearance);
    for (const profileName in migrated.barProfiles || {}) {
        const profile = migrated.barProfiles[profileName];
        const padding = profile.barTransparent
            ? (profile.pillVerticalPadding === undefined ? undefined : profile.pillVerticalPadding + 2)
            : profile.elementVerticalPadding;
        if (profile.barElements === undefined || padding === undefined)
            continue;
        profile.barElements = BarProfileModel.setElementOption(profile.barElements, "workspaces",
            "verticalPadding", padding);
    }

    return { appearance: migrated, monitors: monitors };
}

// Step 14: the bar elements' icons get a size of their own, starting as the
// text size they followed.
function seedIconSize(appearance, monitors) {
    const migrated = cloneValue(appearance);
    for (const profileName in migrated.barProfiles || {}) {
        const profile = migrated.barProfiles[profileName];
        if (profile.textSize !== undefined && profile.iconSize === undefined)
            profile.iconSize = profile.textSize;
    }

    return { appearance: migrated, monitors: monitors };
}

// Step 15: groups get a horizontal padding of their own, starting as the
// component spacing they followed.
function seedGroupPadding(appearance, monitors) {
    const migrated = cloneValue(appearance);
    for (const profileName in migrated.barProfiles || {}) {
        const profile = migrated.barProfiles[profileName];
        if (profile.spacing !== undefined && profile.groupHorizontalPadding === undefined)
            profile.groupHorizontalPadding = profile.spacing;
    }

    return { appearance: migrated, monitors: monitors };
}

// Step 16: the bar style, stored as two switches (transparent, and docked on
// top of it), becomes one bar style setting. The docked switch on an opaque bar
// only made its pills transparent, so that bar keeps transparent pills.
function singleBarStyle(appearance, monitors) {
    const migrated = cloneValue(appearance);
    for (const profileName in migrated.barProfiles || {}) {
        const profile = migrated.barProfiles[profileName];
        if (profile.barTransparent === undefined && profile.transparentBarSlanted === undefined)
            continue;
        if (profile.barTransparent)
            profile.barStyle = profile.transparentBarSlanted ? "docked" : "transparent";
        else {
            profile.barStyle = "opaque";
            if (profile.transparentBarSlanted)
                profile.pillsTransparent = true;
        }
        delete profile.barTransparent;
        delete profile.transparentBarSlanted;
    }

    return { appearance: migrated, monitors: monitors };
}

// The live places step 17 gives, frozen as they were then: whatever the
// defaults (BarProfileModel.capsulePlacesShowing) become later, the step
// places the same.
const historicLivePlaces = Object.freeze({
    media: "liveLeft", recording: "liveRight", privacy: "liveRight", pomodoro: "liveRight"
});

// The collapsed places step 17 makes of a list of `shown` elements: the
// historic live places, every other listed element shown (the battery among
// them, which only became live later) and the rest hidden.
function historicCapsulePlaces(shown) {
    const places = {};
    for (const id of BarProfileModel.elementIds) {
        if (BarProfileModel.capsulePlacesFor(id).length === 0)
            continue;
        places[id] = historicLivePlaces[id] || (shown.indexOf(id) !== -1 ? "shown" : "hidden");
    }
    return places;
}

// Step 17: a capsule profile's list of the bar elements its collapsed capsule
// shows becomes a collapsed place for each bar element: the elements it
// listed stay shown, media goes live left and the recording indicator, the
// privacy indicator and the pomodoro live right, as they were drawn, and
// every other element is hidden (historicCapsulePlaces). A profile with no
// list, or one that isn't a list, gets the default places when it loads,
// which are what its capsule showed without one.
function capsulePlacesFromShownElements(appearance, monitors) {
    const migrated = cloneValue(appearance);
    for (const profileName in migrated.barProfiles || {}) {
        const profile = migrated.barProfiles[profileName];
        if (profile.capsuleElements === undefined)
            continue;
        if (profile.capsulePlaces === undefined && Array.isArray(profile.capsuleElements))
            profile.capsulePlaces = historicCapsulePlaces(profile.capsuleElements);
        delete profile.capsuleElements;
    }

    return { appearance: migrated, monitors: monitors };
}

// Step 18: media's "title visible" and battery's "percentage visible" become
// their Show text option, both on the bar and in a capsule at rest, so they
// look as they did; the old options are dropped.
const legacyTextOptions = { media: "titleVisible", battery: "percentageVisible" };

function textVisibleFromLegacyOptions(appearance, monitors) {
    const migrated = cloneValue(appearance);
    for (const profileName in migrated.barProfiles || {}) {
        const barElements = migrated.barProfiles[profileName].barElements || {};
        for (const zoneName of zoneNames) {
            for (const entry of barElements[zoneName] || []) {
                const legacy = legacyTextOptions[entry.id];
                if (!legacy || !entry.options || entry.options[legacy] === undefined)
                    continue;
                entry.options.textVisible = entry.options[legacy];
                entry.options.restTextVisible = entry.options[legacy];
                delete entry.options[legacy];
            }
        }
    }

    return { appearance: migrated, monitors: monitors };
}

// A new bar element `id` placed right after `anchorId` in a profile's saved
// `barElements`, in place: in the anchor's group if it is in one (it joins
// the previous element, or the next one joins it), and on if the anchor is.
// Nothing changes without the anchor, or when the profile already lists `id`
// in any zone.
function insertAfter(barElements, anchorId, id) {
    const lists = zoneNames.map(zoneName => (barElements || {})[zoneName] || []);
    if (lists.some(list => list.some(element => element.id === id)))
        return;

    for (const list of lists) {
        const index = list.findIndex(element => element.id === anchorId);
        if (index === -1)
            continue;
        const anchor = list[index];
        const next = list[index + 1];
        const element = { id: id, enabled: anchor.enabled !== false };
        if (anchor.joinPrevious === true || (next !== undefined && next.joinPrevious === true))
            element.joinPrevious = true;
        list.splice(index + 1, 0, element);
    }
}

// Step 19: the pomodoro's countdown, part of the clock until now, becomes a
// bar element of its own, right after the clock and in the clock's group if
// it is in one (it joins the previous element, or the next one joins it), so
// the bar looks as it did. It is on if the clock is, and a capsule shows it
// collapsed wherever it showed the clock. A profile without bar elements or
// collapsed places gets the defaults when it loads, which already have it
// beside the clock.
function pomodoroBesideTheClock(appearance, monitors) {
    const migrated = cloneValue(appearance);
    for (const profileName in migrated.barProfiles || {}) {
        const profile = migrated.barProfiles[profileName];
        const places = profile.capsulePlaces;
        if (places && typeof places === "object" && places.clock !== undefined)
            places.pomodoro = places.clock;

        insertAfter(profile.barElements, "clock", "pomodoro");
    }

    return { appearance: migrated, monitors: monitors };
}

// Step 20: profiles get notifications in the capsule, off, so new
// notifications stay toasts until a capsule profile turns it on.
function seedCapsuleNotifications(appearance, monitors) {
    const migrated = cloneValue(appearance);
    for (const profileName in migrated.barProfiles || {}) {
        const profile = migrated.barProfiles[profileName];
        if (profile.capsuleNotifications === undefined)
            profile.capsuleNotifications = false;
    }

    return { appearance: migrated, monitors: monitors };
}

// Step 21: the pomodoro can be a live element, and a capsule shows it live
// right of the workspace pills, after the recording indicator where the
// profile lists that before it. A profile without collapsed places gets the
// defaults when it loads, which already place it there.
function pomodoroLiveRight(appearance, monitors) {
    const migrated = cloneValue(appearance);
    for (const profileName in migrated.barProfiles || {}) {
        const places = migrated.barProfiles[profileName].capsulePlaces;
        if (places && typeof places === "object")
            places.pomodoro = "liveRight";
    }

    return { appearance: migrated, monitors: monitors };
}

// Step 22: the privacy indicator, a new bar element for the apps using the
// microphone or a camera, goes right after the recording indicator, in its
// group if it is in one (it joins the previous element, or the next one
// joins it), on if the recording indicator is. A capsule shows it live right
// of the workspace pills, so from the pills outward the recording indicator,
// the privacy indicator, then the pomodoro. A profile without bar elements
// or collapsed places gets the defaults when it loads, which already place
// it there.
function privacyAfterRecording(appearance, monitors) {
    const migrated = cloneValue(appearance);
    for (const profileName in migrated.barProfiles || {}) {
        const profile = migrated.barProfiles[profileName];
        const places = profile.capsulePlaces;
        if (places && typeof places === "object")
            places.privacy = "liveRight";

        insertAfter(profile.barElements, "recording", "privacy");
    }

    return { appearance: migrated, monitors: monitors };
}

// Step 23: nothing reads the workspace padding any more, so saved profiles
// drop it.
function dropWorkspacePadding(appearance, monitors) {
    const migrated = cloneValue(appearance);
    for (const profileName in migrated.barProfiles || {})
        delete migrated.barProfiles[profileName].workspacePadding;

    return { appearance: migrated, monitors: monitors };
}

// The step for a new desktop widget: every monitor with saved desktop
// widgets gets `widget` with `defaults`, its settings when it came (not the
// model's current defaults, which can change later), under what it already
// saved of it. Monitors with none saved get the defaults when they load.
function seedDesktopWidget(widget, defaults) {
    return (appearance, monitors) => {
        const migrated = cloneValue(monitors);
        const displaySettings = (migrated && migrated.displaySettings) || {};
        for (const monitorName in displaySettings) {
            const widgets = displaySettings[monitorName].desktopWidgets;
            if (widgets && typeof widgets === "object")
                widgets[widget] = Object.assign(cloneValue(defaults), widgets[widget]);
        }

        return { appearance: appearance, monitors: migrated };
    };
}

const migrationSteps = [
    migrateDesktopWidgetsPerMonitor, migrateBarElementOrder, assignActiveProfileToMonitors,
    migrateBarGroups, dropDensityPreset, foldLiveSettingsIntoProfiles, explicitMonitorEntries,
    moveOptionsOntoElements, renameElementVerticalPadding, seedControlCenterTiles,
    seedWorkspaceRadius, splitBarBorder, seedWorkspaceVerticalPadding,
    seedIconSize, seedGroupPadding, singleBarStyle, capsulePlacesFromShownElements,
    textVisibleFromLegacyOptions, pomodoroBesideTheClock, seedCapsuleNotifications,
    pomodoroLiveRight, privacyAfterRecording, dropWorkspacePadding,
    // Step 24: the Notifications desktop widget.
    seedDesktopWidget("notifications", { enabled: false, position: "bottom-right" }),
    // Step 25: the Disks desktop widget.
    seedDesktopWidget("disks", { enabled: false, position: "top-right" }),
    // Step 26: the Battery desktop widget, off, at top-right.
    seedDesktopWidget("battery", { enabled: false, position: "top-right" }),
    // Step 27: the World clock desktop widget.
    seedDesktopWidget("worldClock", { enabled: false, position: "top-left", zones: [] })
];
const schemaVersion = migrationSteps.length;

function stateVersion(appearance) {
    return appearance && appearance.schemaVersion !== undefined ? appearance.schemaVersion : 0;
}

function needsMigration(appearance) {
    return stateVersion(appearance) < schemaVersion;
}

// Both files brought to the current schema version. Already migrated files
// come back unchanged (as copies).
function migrate(appearance, monitors) {
    let state = { appearance: cloneValue(appearance), monitors: cloneValue(monitors) };

    for (let version = stateVersion(appearance); version < schemaVersion; version++) {
        state = migrationSteps[version](state.appearance, state.monitors);
        state.appearance.schemaVersion = version + 1;
    }

    return state;
}
