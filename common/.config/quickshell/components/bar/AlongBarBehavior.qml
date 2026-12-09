import QtQuick
import "../BarPosition.js" as BarPosition

// Animates x or width on a top or bottom bar and y or height on a side bar, what
// runs along the bar: across it, things follow the bar at once.
Behavior {
    id: root

    required property var appearance
    property int duration: appearance.motion.medium
    // A spring instead, e.g. appearance.motion.capsule.expand: { duration,
    // easing, overshoot }, as NumberAnimation takes them.
    property var spring: null

    enabled: ["x", "width"].includes(targetProperty.name) !== BarPosition.sideBar(appearance.barPosition)

    NumberAnimation {
        duration: root.spring ? root.spring.duration : root.duration
        easing.type: root.spring ? root.spring.easing : root.appearance.motion.easing
        easing.overshoot: root.spring ? root.spring.overshoot : 1.70158
    }
}
