import QtQuick
import "../../config" as Config
import "../../config/DesktopWidgetsModel.js" as DesktopWidgetsModel

// A desktop widget's card: shown while its widget is on, placed at its
// position in the area its window fills, stacked with the monitor's other
// desktop widgets at that position (DesktopStack). Each desktop widget is a
// DesktopCard with its own `widget` name, size and contents.
Rectangle {
    id: card

    // The desktop widget's name in the desktop widgets model.
    required property string widget
    required property var appearance
    // The desktop widgets configuration of the monitor.
    required property var desktop
    required property DesktopStack stack

    readonly property string position: desktop[widget].position
    // Whether it shows; a widget with nothing to show narrows it down.
    property bool active: desktop[widget].enabled
    // Whether it has controls: its window takes clicks over it while it
    // shows. Desktop widgets are only looked at unless decided otherwise.
    property bool interactive: false
    readonly property Config.Theme theme: Config.Theme {}
    // Where it sits in its window: at its position, at its place in the stack.
    readonly property var placed: DesktopWidgetsModel.cardPosition(position,
        { width: width, height: height },
        { width: parent.width, height: parent.height },
        stack.place(widget),
        desktop.edgePadding)

    visible: active
    radius: appearance.radius
    color: Qt.rgba(theme.surface.r, theme.surface.g, theme.surface.b, 0.70)
    border.color: theme.border
    border.width: 1
    x: placed.x
    y: placed.y

    Component.onCompleted: stack.add(card)
    Component.onDestruction: stack.remove(card)
}
