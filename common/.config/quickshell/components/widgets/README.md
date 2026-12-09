# Widgets

Place reusable, self-contained visual widgets here.

## Desktop widgets

Each desktop widget (see *Desktop widget* in `GLOSSARY.md`) is its own
component, a `DesktopCard` with its `widget` name, size and contents:
`MediaDesktopWidget.qml`, `SystemDesktopWidget.qml` (its tiles: `SystemTile.qml`,
`SystemGraph.qml`; their colours and texts: `SystemDesktop.js`), `CalendarDesktopWidget.qml`,
`NetworkDesktopWidget.qml`, `WeatherDesktopWidget.qml`, `CavaDesktopWidget.qml`,
`NotificationsDesktopWidget.qml` (what it shows: `NotificationsDesktop.js`),
`DisksDesktopWidget.qml` (its disks from df's output: `Disks.js`),
`BatteryDesktopWidget.qml` (`BatteryDesktop.js`) and
`WorldClockDesktopWidget.qml` (`WorldClock.js`).
`DesktopWidgets.qml` only puts them in each monitor's windows. Placement and
stacking are shared: a `DesktopCard` is shown while its widget is on (narrow
it down with `active`), adds itself to the monitor's `DesktopStack`, and
takes its place from its own height and the stack order
(`DesktopWidgetsModel.stackPlace`), whichever window it is in.
`FollowedPlayer.qml` is the player the Media and Cava widgets follow.
`SystemTimeZones.qml` is the system's zone names, for the World clock and its
settings.

Desktop widgets are only looked at: their window takes no clicks. A card
with controls sets `interactive: true` (only Media does), and the cards'
window then takes clicks over it while it shows, following it as it moves,
resizes or hides (`DesktopWidgetsModel.inputRegions`); clicks anywhere else reach
the desktop. The window stays on the bottom layer, so windows cover it.

To add a desktop widget:

1. Add its entry to `desktopWidgets` in `config/DesktopWidgetsModel.js`: its
   name, label, icon, the labels of its own settings (for the settings
   search) and its defaults (`enabled: false` and its position). The settings
   then show its switch, its position and its place in the stack order.
2. Write `<Name>DesktopWidget.qml`, a `DesktopCard` with `widget: "<name>"`, a
   fixed width and height (the stack reads `height`), and whatever services
   it needs as required properties.
3. Put it in the desktop widgets' window in `DesktopWidgets.qml` with
   `appearance`, `desktop` and `stack`. A service the widget needs that the
   desktop widgets don't have yet comes in as a required property of
   `DesktopWidgets` from `shell.qml`.
4. Its own settings, if any, go in `components/panels/DesktopWidgetsMonitorSettings.qml`,
   shown only for its widget, as the weather's location is.
5. Add a schema migration step, `seedDesktopWidget("<name>", <its defaults>)`
   at the end of `migrationSteps` in `config/SchemaMigrations.js`, and commit
   `config/monitors.json` already migrated, with `schemaVersion` in
   `config/appearance.json` bumped to match (`tst_schemaMigrationFiles.qml`).
