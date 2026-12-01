import QtQuick

// Whether SUPER+I holds the capsule expanded: from one press until the next,
// or until the pointer leaves the capsule or a popup opens inside it.
Item {
    id: root

    // Whether the pointer is over the capsule now.
    property bool hovering: false
    // Whether the keybind holds the capsule expanded.
    readonly property alias toggled: state.toggled

    // Expands the capsule, or collapses it if the keybind expanded it.
    function toggle() {
        state.toggled = !state.toggled;
    }

    // Collapses it, as a popup opening inside the capsule does.
    function release() {
        state.toggled = false;
    }

    onHoveringChanged: {
        if (!hovering)
            state.toggled = false;
    }

    QtObject {
        id: state

        property bool toggled: false
    }
}
