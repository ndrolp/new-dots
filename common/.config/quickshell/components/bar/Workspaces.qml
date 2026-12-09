import QtQuick
import "../BarPosition.js" as BarPosition
import "../../config" as Config
import "../../config/BarProfileModel.js" as BarProfileModel
import "BarLayout.js" as BarLayout
import "../../services/WorkspaceState.js" as WorkspaceState
import ".." as Components

Rectangle {
    id: root

    required property var appearance
    // Inside a group the shared background replaces this element's pill.
    property bool grouped: false
    required property var monitorScreen
    required property var monitors
    required property var workspaceService

    readonly property bool ownPill: !BarProfileModel.opaque(appearance) && !grouped
    readonly property var options: BarProfileModel.elementOptions(appearance.barElements, "workspaces")

    // The workspaces it shows on its monitor, in order: all of them, or with
    // hideEmpty only those active, with windows or asking for attention.
    readonly property var shownWorkspaceIds: workspaceService.workspacesForScreen(
        monitorScreen,
        monitors.workspacesFor(workspaceService.monitorDescriptionForScreen(monitorScreen))
    ).filter(workspaceId => !options.hideEmpty
        || workspaceService.isActive(workspaceId)
        || workspaceService.isOccupied(workspaceId)
        || workspaceService.isUrgent(workspaceId))

    readonly property bool sideBar: BarPosition.sideBar(appearance.barPosition)
    // GNOME's look: a dot per workspace, the shown one stretched long.
    readonly property bool dots: options.style === "gnome"
    readonly property real dotSize: Math.max(4, Math.round(appearance.textSize * 0.5))
    readonly property real activeDotLength: dotSize * 4
    // The numbers style moves on the capsule's expanding spring: it
    // overshoots a little and settles (none with reduce motion).
    readonly property var spring: dots ? null : appearance.motion.capsule.expand
    readonly property real buttonLength: appearance.workspaceButtonSize
    readonly property real activeButtonLength: buttonLength + appearance.activeWorkspaceHorizontalPadding * 2
    // Where the focused workspace's button is headed along the line of
    // buttons, { start, length }, or null when none of them is focused. The
    // numbers style's highlight slides there, as GNOME's indicator does,
    // rather than one button fading out as the next fades in.
    readonly property var activeSpan: {
        let start = 0;
        for (const workspaceId of shownWorkspaceIds) {
            const active = workspaceService.isActive(workspaceId);
            const length = active ? activeButtonLength : buttonLength;
            if (active)
                return { start: start, length: length };
            start += length + workspaceStack.spacing;
        }
        return null;
    }
    // How thick the buttons are across the bar: on an opaque bar they fill it
    // but for the vertical padding on either side.
    readonly property real buttonThickness: !BarProfileModel.opaque(appearance)
        ? appearance.workspaceButtonSize - 2
        : Math.max(1, appearance.barHeight - options.verticalPadding * 2)
    // The element wraps its line of buttons, which runs along the bar, and its
    // own pill adds the vertical padding on either side.
    readonly property var size: BarLayout.size(appearance,
        (sideBar ? workspaceStack.implicitHeight : workspaceStack.implicitWidth) + (ownPill ? 16 : 0),
        buttonThickness + (ownPill ? options.verticalPadding * 2 : 0))

    implicitWidth: size.width
    implicitHeight: size.height
    width: implicitWidth
    height: implicitHeight
    radius: appearance.radius
    color: BarProfileModel.transparent(appearance) && !appearance.pillsTransparent && !grouped
        ? theme.surface : "transparent"
    border.width: BarProfileModel.elementBorderDrawn(appearance) && !grouped ? 1 : 0
    border.color: appearance.elementBorder ? theme.border : "transparent"

    Behavior on color {
        ColorAnimation {
            duration: root.appearance.motion.short
        }
    }

    AlongBarBehavior on width { appearance: root.appearance }
    AlongBarBehavior on height { appearance: root.appearance }

    // Scrolling goes to the next or previous workspace it shows, at most one
    // per touchpad gesture, stopping at either end.
    Components.WheelStepHandler {
        onStepped: step => WorkspaceState.scroll(root.workspaceService, root.monitorScreen,
            root.shownWorkspaceIds, step)
    }

    ElementStack {
        id: workspaceStack

        anchors.centerIn: parent
        appearance: root.appearance
        spacing: root.dots ? Math.max(root.dotSize, root.appearance.spacing) : root.appearance.spacing

        move: Transition {
            NumberAnimation {
                properties: "x,y"
                duration: root.appearance.motion.medium
                easing.type: root.appearance.motion.easing
            }
        }

        Repeater {
            model: root.shownWorkspaceIds

            delegate: Rectangle {
                id: workspaceButton

                required property var modelData
                readonly property int workspaceId: modelData
                readonly property bool active: root.workspaceService.isActive(workspaceId)
                readonly property bool occupied: root.workspaceService.isOccupied(workspaceId)
                readonly property int toplevelCount: root.workspaceService.toplevelCount(workspaceId)
                readonly property bool urgent: !active
                    && root.workspaceService.isUrgent(workspaceId)
                readonly property string workspaceGlyph: root.options.glyphsEnabled
                    && root.options.glyphs.length >= workspaceId
                    ? String(root.options.glyphs[workspaceId - 1]).trim() : ""

                readonly property var size: BarLayout.size(appearance, root.dots
                    ? (active ? root.activeDotLength : root.dotSize)
                    : active ? root.activeButtonLength : root.buttonLength, root.buttonThickness)

                width: size.width
                height: size.height
                radius: root.options.radius
                // The focused one's accent is the highlight sliding behind it.
                color: root.dots || active ? "transparent" : urgent
                    ? Qt.rgba(theme.red.r, theme.red.g, theme.red.b, 0.22)
                    : occupied && BarProfileModel.elementPillsDrawn(appearance)
                        && !root.grouped
                        ? theme.surface : "transparent"
                border.color: urgent ? theme.red : "transparent"
                border.width: urgent ? 1 : 0

                AlongBarBehavior on width { appearance: root.appearance; spring: root.spring }
                AlongBarBehavior on height { appearance: root.appearance; spring: root.spring }
                AlongBarBehavior on x { appearance: root.appearance; spring: root.spring }
                AlongBarBehavior on y { appearance: root.appearance; spring: root.spring }

                Behavior on color {
                    ColorAnimation {
                        duration: root.appearance.motion.short
                    }
                }

                // The dot, in the GNOME style: the shown workspace's in the
                // text color, one asking for attention red, one with windows
                // dimmer and an empty one dimmest; hovered, a little brighter.
                Rectangle {
                    readonly property var size: BarLayout.size(appearance, workspaceButton.width
                        + workspaceButton.height - root.buttonThickness, root.dotSize)
                    readonly property real alpha: workspaceButton.active ? 1
                        : (workspaceButton.occupied ? 0.5 : 0.25) + (hover.hovered ? 0.25 : 0)

                    anchors.centerIn: parent
                    visible: root.dots
                    width: size.width
                    height: size.height
                    radius: root.dotSize / 2
                    color: workspaceButton.urgent ? theme.red
                        : Qt.rgba(theme.text.r, theme.text.g, theme.text.b, alpha)

                    Behavior on color {
                        ColorAnimation {
                            duration: root.appearance.motion.short
                        }
                    }
                }

                ShellText {
                    visible: !root.dots
                    anchors.centerIn: parent
                    text: workspaceButton.workspaceGlyph !== ""
                        ? workspaceButton.workspaceGlyph : workspaceButton.workspaceId
                    color: workspaceButton.active ? theme.background : workspaceButton.urgent
                        ? theme.red : workspaceButton.occupied ? theme.text : theme.textDisabled
                    font.family: theme.fontFamily
                    font.pixelSize: appearance.textSize
                    font.bold: true

                    Behavior on color {
                        ColorAnimation {
                            duration: root.appearance.motion.brief
                        }
                    }

                }

                Rectangle {
                    anchors.right: parent.right
                    anchors.rightMargin: -3
                    anchors.top: parent.top
                    anchors.topMargin: -3
                    width: 12
                    height: 12
                    radius: width / 2
                    color: workspaceButton.urgent ? theme.red : theme.backgroundSecondary
                    border.color: workspaceButton.urgent ? theme.red : theme.border
                    border.width: 1
                    visible: root.options.appCountVisible && !root.dots
                        && workspaceButton.occupied && !workspaceButton.active
                    z: 2

                    ShellText {
                        anchors.centerIn: parent
                        text: workspaceButton.toplevelCount > 9 ? "9+" : workspaceButton.toplevelCount
                        color: workspaceButton.urgent ? theme.background : theme.textMuted
                        font.pixelSize: 7
                        font.bold: true
                    }
                }

                HoverHandler {
                    id: hover
                }

                Rectangle {
                    visible: !root.dots
                    anchors.fill: parent
                    radius: root.options.radius
                    color: theme.surfaceHover
                    opacity: hover.hovered && !workspaceButton.active ? 1 : 0

                    Behavior on opacity {
                        NumberAnimation {
                            duration: root.appearance.motion.short
                        }
                    }

                    ShellText {
                        anchors.centerIn: parent
                        text: workspaceButton.workspaceGlyph !== ""
                            ? workspaceButton.workspaceGlyph : workspaceButton.workspaceId
                        color: theme.text
                        font.family: theme.fontFamily
                        font.pixelSize: appearance.textSize
                        font.bold: true
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    // The dots are small: each takes clicks a little past its edges.
                    anchors.margins: root.dots ? -workspaceStack.spacing / 2 : 0
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.workspaceService.switchTo(workspaceButton.workspaceId)
                }
            }
        }
    }

    // The numbers style's highlight behind the focused workspace's button. It
    // stays where it was while no workspace here is focused, and fades.
    Rectangle {
        id: highlight

        property var span: ({ start: 0, length: root.activeButtonLength })
        readonly property var size: BarLayout.size(root.appearance, span.length, root.buttonThickness)

        // Declared after the buttons, so they stay the element's first child,
        // but drawn beneath them.
        z: -1
        visible: !root.dots
        x: workspaceStack.x + (root.sideBar ? (workspaceStack.width - width) / 2 : span.start)
        y: workspaceStack.y + (root.sideBar ? span.start : (workspaceStack.height - height) / 2)
        width: size.width
        height: size.height
        radius: root.options.radius
        color: theme.accent
        opacity: root.activeSpan ? 1 : 0

        Connections {
            target: root

            function onActiveSpanChanged() {
                if (root.activeSpan)
                    highlight.span = root.activeSpan;
            }
        }

        Component.onCompleted: {
            if (root.activeSpan)
                span = root.activeSpan;
        }

        AlongBarBehavior on x { appearance: root.appearance; spring: root.spring }
        AlongBarBehavior on y { appearance: root.appearance; spring: root.spring }
        AlongBarBehavior on width { appearance: root.appearance; spring: root.spring }
        AlongBarBehavior on height { appearance: root.appearance; spring: root.spring }

        Behavior on opacity {
            NumberAnimation {
                duration: root.appearance.motion.short
            }
        }
    }

    Config.Theme {
        id: theme
    }
}
