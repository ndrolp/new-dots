import QtQuick

// When hovering the capsule expands it: after the pointer rests on it for a
// moment, so a quick pass doesn't, and until a while after the pointer leaves.
// These are timings, not animations: Reduce motion leaves them as they are.
// A popup opening inside the capsule folds it at once (fold()); the pointer
// still on it doesn't expand it again, only once it has left and come back.
Item {
    id: root

    // Whether the pointer is over the capsule now.
    property bool hovering: false
    // How long the pointer rests on the capsule before it expands, in ms.
    property int expandDelay: 150
    // How long the capsule stays expanded after the pointer leaves, in ms.
    property int collapseDelay: 400
    // Whether hovering holds the capsule expanded.
    readonly property alias expanded: state.expanded

    // Folds the capsule now, though the pointer is over it, as a popup
    // opening inside it does; hovering expands it again only after the
    // pointer has left it.
    function fold() {
        expandTimer.stop();
        collapseTimer.stop();
        state.expanded = false;
        state.folded = hovering;
    }

    onHoveringChanged: {
        if (hovering) {
            collapseTimer.stop();
            if (!state.expanded && !state.folded)
                expandTimer.restart();
        } else {
            state.folded = false;
            expandTimer.stop();
            if (state.expanded)
                collapseTimer.restart();
        }
    }

    QtObject {
        id: state

        property bool expanded: false
        // Folded under the pointer, which must leave before it expands again.
        property bool folded: false
    }

    Timer {
        id: expandTimer

        interval: root.expandDelay
        onTriggered: state.expanded = true
    }

    Timer {
        id: collapseTimer

        interval: root.collapseDelay
        onTriggered: state.expanded = false
    }
}
