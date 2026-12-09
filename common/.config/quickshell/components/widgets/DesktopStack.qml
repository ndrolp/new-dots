import QtQuick
import "../../config/DesktopWidgetsModel.js" as DesktopWidgetsModel

// The desktop widgets of one monitor, as they stack at their positions. Each
// DesktopCard adds itself while it exists, whichever window it is in, and
// asks for its place with `place`: its offset from its edge and the height of
// its whole stack, from the cards' own heights and whether they show.
QtObject {
    id: stack

    // The desktop widgets configuration of the monitor.
    required property var desktop

    property var cards: []
    readonly property var order: DesktopWidgetsModel.desktopWidgetOrder(desktop)
    readonly property var entries: cards.map(card => ({
        widget: card.widget, position: card.position, height: card.height, shown: card.active
    }))

    function add(card) {
        cards = cards.concat([card]);
    }

    function remove(card) {
        cards = cards.filter(candidate => candidate !== card);
    }

    function place(widget) {
        return DesktopWidgetsModel.stackPlace(order, entries, widget);
    }
}
