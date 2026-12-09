import Quickshell
import QtQuick
import "components/panels" as Panels
import "components/widgets" as Widgets
import "config" as Config
import "modules" as Modules
import "services" as Services

// Puts the shell together: the config files and services are created once
// here and handed to each part. Each part in modules/ owns whether it is
// open and its IPC handler.
ShellRoot {
    id: shell

    Config.Theme {
        id: theme
    }

    Config.Appearance {
        id: appearance
    }

    Config.Monitors {
        id: monitors
    }

    Config.SchemaMigration {
        appearance: appearance
        monitors: monitors
    }

    Config.Wallpapers {
        id: wallpapers
    }

    Config.Bookmarks {
        id: bookmarks
    }

    Config.Plugins {
        id: plugins
    }

    Services.WorkspaceService {
        id: workspaceService
    }

    Services.Pomodoro {
        id: pomodoro
    }

    Services.NotificationHistory {
        id: notificationHistory
    }

    Services.Cava {
        id: cava
    }

    Services.SystemMonitor {
        id: systemMonitor
    }

    Services.ClipboardHistory {
        id: clipboardHistory
    }

    Services.LauncherHistory {
        id: launcherHistory

        recentLimit: plugins.launcherRecentLimit
    }

    Services.ScreenCapture {
        id: screenCapture
    }

    Services.KeepAwake {
        id: keepAwake
    }

    Services.AppMenuBridge {
        id: appMenuBridge
    }

    Services.ScreenShares {
        id: screenShares
    }

    Services.DeviceCaptures {
        id: deviceCaptures
    }

    Services.MonitorSetups {
        id: monitorSetups

        locked: lockModule.locked
    }

    Services.WebApps {
        id: webApps
    }

    Services.WindowAppearance {
        id: windowAppearance
    }

    Services.Printers {
        id: printers
    }

    // An added printer leaves the discovered ones and joins the printers.
    Services.DiscoveredPrinters {
        id: discoveredPrinters

        printers: printers.printers
        onAdded: printers.refresh()
    }

    Services.AndroidDevices {
        id: androidDevices
    }

    // Pairs new Android devices, reading mDNS from the Android devices service.
    Services.AndroidPairing {
        id: androidPairing

        devices: androidDevices
    }

    Services.Scanners {
        id: scanners

        appearance: appearance
    }

    Services.NightLight {
        id: nightLight

        appearance: appearance
    }

    Modules.MonitorChange {
        appearance: appearance
        monitorSetups: monitorSetups
    }

    Modules.QuickSwitch {
        appearance: appearance
        monitorSetups: monitorSetups
    }

    Modules.MonitorToast {
        appearance: appearance
        monitorSetups: monitorSetups
        settings: settings
        bar: bar
    }

    Modules.Lock {
        id: lockModule

        wallpapers: wallpapers
        appearance: appearance
    }

    Modules.LowBattery {}

    Modules.FailedReload {}

    Modules.Osd {
        id: osd

        appearance: appearance
        bar: bar
    }

    Modules.KeepAwake {
        keepAwake: keepAwake
        osd: osd
    }

    Modules.PowerWatch {
        osd: osd
    }

    Modules.BarProfiles {
        id: barProfiles

        appearance: appearance
        monitors: monitors
        workspaceService: workspaceService
        osd: osd
    }

    Modules.Notifications {
        id: notifications

        appearance: appearance
        monitors: monitors
        workspaceService: workspaceService
        notificationHistory: notificationHistory
        controlCenter: controlCenter
        bar: bar
    }

    Panels.BackgroundClock {
        appearance: appearance
        monitors: monitors
    }

    Widgets.DesktopWidgets {
        appearance: appearance
        monitors: monitors
        systemMonitor: systemMonitor
        cava: cava
        notificationHistory: notificationHistory
    }

    Modules.WallpaperSelector {
        id: wallpaperSelector

        appearance: appearance
        wallpapers: wallpapers
        bar: bar
    }

    Modules.ThemeSelector {
        id: themeSelector

        appearance: appearance
        bar: bar
        wallpapers: wallpapers
    }

    Modules.ApplicationLauncher {
        id: applicationLauncher

        appearance: appearance
        bar: bar
        launcherHistory: launcherHistory
        plugins: plugins
    }

    Modules.PowerMenu {
        id: powerMenu

        appearance: appearance
        bar: bar
    }

    Modules.ClipboardSelector {
        id: clipboardSelector

        appearance: appearance
        bar: bar
        clipboardHistory: clipboardHistory
        plugins: plugins
    }

    Modules.QuickSearch {
        id: quickSearch

        appearance: appearance
        bar: bar
        bookmarks: bookmarks
        plugins: plugins
    }

    Modules.UnifiedSearch {
        id: unifiedSearch

        appearance: appearance
        bar: bar
        bookmarks: bookmarks
        clipboardHistory: clipboardHistory
        monitors: monitors
        workspaceService: workspaceService
        plugins: plugins
        settings: settings
        keybindCheatsheet: keybindCheatsheet
        webAppMaker: webAppMaker
        printersPanel: printersPanel
        androidDevicesPanel: androidDevicesPanel
    }

    Modules.WebApps {
        id: webAppMaker

        appearance: appearance
        webApps: webApps
        plugins: plugins
    }

    Modules.Printers {
        id: printersPanel

        appearance: appearance
        printers: printers
        discoveredPrinters: discoveredPrinters
        scanners: scanners
        plugins: plugins
    }

    Modules.AndroidDevices {
        id: androidDevicesPanel

        appearance: appearance
        androidDevices: androidDevices
        androidPairing: androidPairing
        plugins: plugins
    }

    Modules.KeybindCheatsheet {
        id: keybindCheatsheet

        appearance: appearance
    }

    Modules.AppMenu {
        id: appMenu

        appearance: appearance
        bar: bar
        bridge: appMenuBridge
        unifiedSearch: unifiedSearch
        settings: settings
        wallpaperSelector: wallpaperSelector
    }

    Modules.AudioOutputSelector {
        id: audioOutputSelector

        appearance: appearance
        bar: bar
        osd: osd
    }

    Modules.CommandLauncher {
        appearance: appearance
        plugins: plugins
    }

    Modules.WindowSwitcher {
        appearance: appearance
        workspaceService: workspaceService
    }

    Modules.WorkspaceOverview {
        appearance: appearance
        monitors: monitors
        workspaceService: workspaceService
    }

    Modules.ScreenCapture {
        id: screenCaptureChooser

        appearance: appearance
        screenCapture: screenCapture
        plugins: plugins
    }

    Modules.ControlCenter {
        id: controlCenter

        bar: bar
        plugins: plugins
        appearance: appearance
        settings: settings
        notificationHistory: notificationHistory
        screenCapture: screenCapture
        clipboardHistory: clipboardHistory
        systemMonitor: systemMonitor
        keepAwake: keepAwake
        nightLight: nightLight
        clipboardSelector: clipboardSelector
        powerMenu: powerMenu
        screenCaptureChooser: screenCaptureChooser
    }

    Modules.QuickSettings {
        appearance: appearance
        plugins: plugins
        barProfiles: barProfiles
        audioOutputSelector: audioOutputSelector
        controlCenter: controlCenter
        settings: settings
        themeSelector: themeSelector
        wallpaperSelector: wallpaperSelector
        powerMenu: powerMenu
    }

    Modules.Settings {
        id: settings

        appearance: appearance
        monitors: monitors
        monitorSetups: monitorSetups
        windowAppearance: windowAppearance
        wallpapers: wallpapers
        bookmarks: bookmarks
        plugins: plugins
        cava: cava
        bar: bar
    }

    Modules.Bar {
        id: bar

        appearance: appearance
        monitors: monitors
        pomodoro: pomodoro
        notificationHistory: notificationHistory
        screenCapture: screenCapture
        keepAwake: keepAwake
        appMenu: appMenu
        controlCenter: controlCenter
        screenShares: screenShares
        deviceCaptures: deviceCaptures
        cava: cava
        systemMonitor: systemMonitor
        workspaceService: workspaceService
        monitorSetups: monitorSetups
        settings: settings
        osd: osd
        capsuleFeatures: ({
            wallpapers: wallpaperSelector,
            launcher: applicationLauncher,
            clipboard: clipboardSelector,
            unifiedSearch: unifiedSearch,
            quickSearch: quickSearch,
            colorschemes: themeSelector,
            powerMenu: powerMenu,
            audioOutputs: audioOutputSelector,
            settings: settings
        })
    }
}
