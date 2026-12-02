import QtQuick
import "." as Panels
import "../bar" as Bar
import "PopupTabSwitch.js" as PopupTabSwitch

// A tabbed popup's body (the clock popup's, the audio popup's): a segmented
// choice of its tabs at the top and, under it, the shown tab's page
// (PopupTabPage.qml, one per tab, declared inside it). It takes the shown
// page's height. Switching tabs while the popup is shown crossfades, as a
// capsule's contents do (PopupTabSwitch.js): the old page fades and shrinks
// to 0.95 while the popup resizes to the new one (on the capsule's spring
// inside a capsule, which follows it), and the new one fades and grows in a
// third of the way through; the pages are cut to the popup as it resizes.
// Opening on a tab, or under Reduce motion, it switches at once.
//
// Choosing a tab only asks (`chosen`): the popup decides which tab is asked
// for and sets `tab`.
Column {
    id: root

    // The popup it is the body of (a BarPopup): its appearance, whether it
    // is open and revealed, inside a capsule, and the height it holds.
    required property var frame
    // The tabs, as the segmented choice takes them ({ label, value, color }).
    property var tabs: []
    // The tab asked for; one it doesn't have asks for its first.
    property string tab: ""
    // The tab chosen in the segmented choice: the one asked for, or the first.
    readonly property string chosenTab: PopupTabSwitch.shownTab(tab, tabs)
    // The tab shown now: the new one from when the crossfade to it starts.
    readonly property string shownTab: crossfade.shownKey === undefined ? "" : crossfade.shownKey
    // The tab fading out while they switch, or null.
    readonly property var previousTab: crossfade.previousKey
    // The crossfade's looks, which the pages take (PopupTabSwitch.tabLook).
    readonly property alias crossfade: crossfade
    readonly property real shownTabHeight: {
        for (const page of tabClip.children) {
            if (page.tab === shownTab)
                return page.implicitHeight;
        }
        return 0;
    }
    // Switching tabs while shown animates; opening doesn't (the reveal covers
    // it), nor does anything under Reduce motion (its timings are 0).
    readonly property bool switchAnimates: frame.open && frame.reveal === 1
    // The height the segmented choice takes above the pages, for a page that
    // fits the popup to the screen (the audio popup's).
    readonly property real choiceHeight: tabChoice.height + spacing
    // The pages, one per tab.
    default property alias pages: tabClip.data

    signal chosen(string tab)

    width: parent ? parent.width : 0
    spacing: 10

    // Resizes to the shown page: at once unless it animates. The popup's
    // window takes the larger of both pages for the whole animation; its
    // surface grows or shrinks inside it, and a capsule round it follows.
    onShownTabHeightChanged: {
        resizing.stop();
        const spring = PopupTabSwitch.resize(frame.appearance.motion, frame.inside, tabClip.height,
            shownTabHeight);
        if (!switchAnimates || spring.duration <= 0) {
            tabClip.height = shownTabHeight;
            frame.heldHeight = 0;
            return;
        }
        frame.heldHeight = Math.max(frame.heldHeight, height,
            tabChoice.height + spacing + shownTabHeight);
        resizing.duration = spring.duration;
        resizing.easing.type = spring.easing;
        resizing.easing.overshoot = spring.overshoot;
        resizing.to = shownTabHeight;
        resizing.start();
    }

    NumberAnimation {
        id: resizing

        target: tabClip
        property: "height"
        onRunningChanged: {
            if (!running)
                root.frame.heldHeight = 0;
        }
    }

    Panels.SettingsChoice {
        id: tabChoice

        width: parent.width
        appearance: root.frame.appearance
        options: root.tabs
        value: root.chosenTab
        onChosen: value => root.chosen(value)
    }

    Item {
        id: tabClip

        // The pages find the body through it (PopupTabPage.body).
        readonly property var tabBody: root

        width: parent.width
        // Cut to the popup while it resizes or the pages crossfade, so
        // neither page spills past it.
        clip: resizing.running || crossfade.changing
        Component.onCompleted: height = root.shownTabHeight

        // Crossfades from the page shown to the one chosen.
        Bar.CapsuleContentTransition {
            id: crossfade

            key: root.chosenTab
            motion: PopupTabSwitch.crossfadeMotion(root.frame.appearance.motion, root.frame.inside,
                root.switchAnimates)
        }
    }
}
