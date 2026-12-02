import QtQuick
import "PopupTabSwitch.js" as PopupTabSwitch

// One tab's page in a tabbed popup's body (TabbedPopupBody.qml): its
// contents stacked top to bottom, as wide as the popup, shown while its tab
// is and taking its part in the crossfade when the tabs switch.
Column {
    id: page

    // The tab it is the page of: its segmented choice option's `value`.
    required property string tab
    // The body it sits in, through the clip it is put in.
    readonly property var body: parent ? parent.tabBody : null
    // Whether its tab is the one shown now (the new one from when the
    // crossfade to it starts), for what should only run while it is seen.
    readonly property bool shown: body !== null && body !== undefined && body.shownTab === tab
    readonly property var look: body ? PopupTabSwitch.tabLook(tab, body.shownTab, body.previousTab,
        body.crossfade) : { visible: false, opacity: 0, scale: 1 }

    width: parent ? parent.width : 0
    visible: look.visible
    opacity: look.opacity
    scale: look.scale
}
