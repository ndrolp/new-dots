import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick
import "../../config/DesktopWidgetsModel.js" as DesktopWidgetsModel

// The desktop widgets of every monitor. Each desktop widget is its own
// DesktopCard (MediaDesktopWidget.qml, SystemDesktopWidget.qml…); this only
// puts them in their windows, and DesktopStack stacks those that share a
// position. See README.md to add one.
Variants {
    id: root

    required property var appearance
    required property var monitors
    required property var systemMonitor
    // The shell's shared cava (services/Cava.qml).
    required property var cava
    // The notification history (services/NotificationHistory.qml).
    required property var notificationHistory

    model: Quickshell.screens

    delegate: Scope {
        id: monitorScope

        required property var modelData

        readonly property var hyprlandMonitor: Hyprland.monitorFor(modelData)
        readonly property string monitorDescription: hyprlandMonitor !== null
            && hyprlandMonitor.description !== "" ? hyprlandMonitor.description : modelData.name
        readonly property var desktop: root.monitors.desktopWidgetsFor(monitorDescription)
        // What the cards take from a bar profile comes from this monitor's
        // own, not from the one being edited in the settings.
        readonly property string profileName: root.monitors.barProfileFor(monitorDescription)
        readonly property var cardAppearance: ({
            radius: root.appearance.barProfileValue(profileName, "radius"),
            textSize: root.appearance.barProfileValue(profileName, "textSize"),
            motion: root.appearance.motion
        })

        FollowedPlayer {
            id: followedPlayer
        }

        DesktopStack {
            id: monitorStack

            desktop: monitorScope.desktop
        }

        // Where the cards' window takes clicks: over each card with controls
        // while it shows, following it as it moves, resizes or hides
        // (DesktopWidgetsModel.inputRegions). The window stays on the bottom layer,
        // so other windows still cover it, and clicks anywhere else reach
        // the desktop.
        Variants {
            id: cardInputRegions

            model: DesktopWidgetsModel.inputRegions(monitorStack.cards.map(card => ({
                interactive: card.interactive,
                active: card.active,
                x: card.x,
                y: card.y,
                width: card.width,
                height: card.height
            })))

            Region {
                required property var modelData

                x: modelData.x
                y: modelData.y
                width: modelData.width
                height: modelData.height
            }
        }

        PanelWindow {
            screen: monitorScope.modelData
            color: "transparent"
            // Normal: the window fills what the monitor's bar leaves free.
            exclusionMode: ExclusionMode.Normal
            WlrLayershell.namespace: "ndro-shell-desktop-widgets"
            WlrLayershell.layer: WlrLayer.Bottom

            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }

            mask: Region {
                regions: cardInputRegions.instances
            }

            MediaDesktopWidget {
                appearance: monitorScope.cardAppearance
                desktop: monitorScope.desktop
                stack: monitorStack
                followed: followedPlayer
                cava: root.cava
            }

            SystemDesktopWidget {
                appearance: monitorScope.cardAppearance
                desktop: monitorScope.desktop
                stack: monitorStack
                systemMonitor: root.systemMonitor
            }

            CalendarDesktopWidget {
                appearance: monitorScope.cardAppearance
                desktop: monitorScope.desktop
                stack: monitorStack
            }

            NetworkDesktopWidget {
                appearance: monitorScope.cardAppearance
                desktop: monitorScope.desktop
                stack: monitorStack
                systemMonitor: root.systemMonitor
            }

            WeatherDesktopWidget {
                appearance: monitorScope.cardAppearance
                desktop: monitorScope.desktop
                stack: monitorStack
            }

            NotificationsDesktopWidget {
                appearance: monitorScope.cardAppearance
                desktop: monitorScope.desktop
                stack: monitorStack
                notificationHistory: root.notificationHistory
            }

            DisksDesktopWidget {
                appearance: monitorScope.cardAppearance
                desktop: monitorScope.desktop
                stack: monitorStack
            }

            BatteryDesktopWidget {
                appearance: monitorScope.cardAppearance
                desktop: monitorScope.desktop
                stack: monitorStack
            }

            // Its times follow the 12/24h option of the monitor's bar clock.
            WorldClockDesktopWidget {
                appearance: monitorScope.cardAppearance
                desktop: monitorScope.desktop
                stack: monitorStack
                twelveHour: root.appearance.monitorClockTwelveHour(root.monitors.displaySettings,
                    monitorScope.monitorDescription)
            }
        }

        // The Cava widget has a window of its own, outside the desktop widgets'
        // layer: Hyprland blurs that layer behind anything not fully
        // transparent, which would frost the wallpaper around the bars' shadow.
        PanelWindow {
            screen: monitorScope.modelData
            color: "transparent"
            // Normal: the same area as the desktop widgets' window.
            exclusionMode: ExclusionMode.Normal
            WlrLayershell.namespace: "ndro-shell-desktop-cava"
            WlrLayershell.layer: WlrLayer.Bottom

            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }

            mask: Region {}

            CavaDesktopWidget {
                appearance: monitorScope.cardAppearance
                desktop: monitorScope.desktop
                stack: monitorStack
                followed: followedPlayer
                cava: root.cava
            }
        }
    }
}
