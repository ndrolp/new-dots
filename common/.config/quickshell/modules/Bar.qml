import Quickshell
import Quickshell.Io
import QtQuick
import "../components/bar" as BarComponents
import "../components/bar/CapsuleRouting.js" as CapsuleRouting
import "OpenPopup.js" as OpenPopup
import "../config/BarProfileModel.js" as BarProfileModel

// A bar on every monitor, and which of their popups is open (OpenPopup.js).
// Its settings button opens the settings panel on that bar, and the bell
// opens the control center, its popup. The control center module
// (`controlCenter`) owns that popup's state and is handed to it; it opens and
// closes it through `openPopup`, `bars()`, `focusedMonitor()` and
// `closePopup()`.
Scope {
    id: root

    required property var appearance
    required property var monitors
    required property var pomodoro
    required property var notificationHistory
    required property var screenCapture
    required property var keepAwake
    // The app menu module (modules/AppMenu.qml), for its bar element and Popup.
    required property var appMenu
    required property var screenShares
    // The apps using the microphone or a camera (services/DeviceCaptures.qml).
    required property var deviceCaptures
    required property var cava
    required property var systemMonitor
    required property var workspaceService
    required property var monitorSetups
    required property var settings
    required property var osd
    // The control center module (modules/ControlCenter.qml).
    required property var controlCenter
    // The features that open inside a capsule instead of full-screen
    // (CapsuleFeature.qml), and the settings panel (Settings.qml): { wallpapers,
    // launcher, clipboard, unifiedSearch, quickSearch, colorschemes, powerMenu,
    // audioOutputs, settings }.
    required property var capsuleFeatures

    property var openPopup: OpenPopup.none

    // A bar element was clicked and its popup is about to open.
    signal barElementOpening(string popup)
    // A capsule hands back new notifications it can't show any more (a popup
    // opened inside it, or it hid for a fullscreen window): they show as
    // toasts (modules/Notifications.qml).
    signal capsuleNotificationsReleased(var notifications)

    function closePopup() {
        root.openPopup = OpenPopup.none;
    }

    // The bars, as OpenPopup.js takes them.
    function bars() {
        const bars = [];
        for (let index = 0; index < barWindows.instances.length; index++) {
            const panel = barWindows.instances[index];
            bars.push({
                window: panel,
                monitor: panel.monitorDescription,
                screen: panel.screen,
                visible: panel.visible,
                capsule: BarProfileModel.capsule(panel.barAppearance),
                popupInside: root.openPopup.window === panel,
                // Hidden while its monitor shows a fullscreen window
                // (CapsuleRouting.hidden): changes go to the OSD instead.
                capsuleHidden: panel.capsuleHidden,
                // Its profile shows new notifications in the capsule
                // (CapsuleRouting.notificationTarget).
                capsuleNotifications: panel.barAppearance.capsuleNotifications
            });
        }
        return bars;
    }

    // The focused monitor's description: IPC opens popups on its bar.
    function focusedMonitor() {
        return root.workspaceService.focusedMonitorDescription();
    }

    // SUPER+I (`capsule toggle`) expands the focused monitor's capsule, or
    // collapses it; on a normal bar it does nothing (CapsuleRouting.toggledBar).
    IpcHandler {
        target: "capsule"

        function toggle(): void {
            const window = CapsuleRouting.toggledBar(root.bars(), root.focusedMonitor());
            if (window !== null)
                window.toggleCapsule();
        }
    }

    BarComponents.Bar {
        id: barWindows

        appearance: root.appearance
        configOpen: root.settings.shown
        activePopup: root.openPopup.popup
        activePopupWindow: root.openPopup.window
        activePopupTab: root.openPopup.tab
        monitors: root.monitors
        pomodoro: root.pomodoro
        notificationHistory: root.notificationHistory
        screenCapture: root.screenCapture
        controlCenter: root.controlCenter
        keepAwake: root.keepAwake
        appMenu: root.appMenu
        screenShares: root.screenShares
        deviceCaptures: root.deviceCaptures
        cava: root.cava
        systemMonitor: root.systemMonitor
        workspaceService: root.workspaceService
        monitorSetups: root.monitorSetups
        capsuleFeatures: root.capsuleFeatures

        onConfigRequested: function(screen, panelWindow) {
            root.settings.toggleOn(panelWindow);
        }

        onPanelReady: function(screen, panelWindow) {
            root.settings.offerWindow(screen, panelWindow);
        }

        // A bar element opens its popup, or closes it if it was open.
        onPopupRequested: function(popup, panelWindow) {
            const next = OpenPopup.requested(root.openPopup, popup, panelWindow);
            if (next !== OpenPopup.none)
                root.barElementOpening(next.popup);
            root.openPopup = next;
        }

        // A bar element that opens no popup was pressed. The settings button
        // is one, so the focus grab is gone before the settings panel opens;
        // the settings panel inside its capsule it leaves to its own click.
        onPopupCloseRequested: function(element) {
            root.openPopup = OpenPopup.pressedWithoutPopup(root.openPopup, element);
        }

        onPopupClosed: function(popup, panelWindow) {
            root.openPopup = OpenPopup.closed(root.openPopup, popup, panelWindow);
        }

        // A tab was chosen inside the open popup (the clock popup's).
        onPopupTabChosen: function(popup, tab, panelWindow) {
            root.openPopup = OpenPopup.tabChosen(root.openPopup, popup, panelWindow, tab);
        }

        onAudioOutputSelected: function(output) {
            root.osd.showAudioOutput(output);
        }

        onAudioOutputVolumeAdjusted: function(volume, muted) {
            root.osd.showVolume(volume, muted);
        }

        onNotificationsReleased: function(notifications) {
            root.capsuleNotificationsReleased(notifications);
        }
    }
}
