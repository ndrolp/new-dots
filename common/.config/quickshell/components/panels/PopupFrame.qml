import Quickshell
import Quickshell.Hyprland
import QtQuick
import "../bar/CapsuleMotion.js" as CapsuleMotion
import "PopupGrab.js" as PopupGrab
import "PopupPlacement.js" as PopupPlacement

// The frame every popup shares: the window placed next to the bar element
// that opened it, hosting the popup surface. A popup only puts its contents
// inside; the window is as tall as they are unless the popup says otherwise.
// On an opaque or docked bar the popup is attached: it hangs from the bar in the
// bar's own color and opacity. On any other transparent bar it floats clear of
// it. On a capsule it is inside the capsule, which grows round it. A focus grab, not the compositor's popup grab, closes it on a click
// outside it and its bar, so the window stays up for the close animation.
PopupWindow {
    id: frame

    // The popup's name, as the bar element that opens it knows it.
    required property string popup
    required property var appearance
    required property var barWindow
    // The bar content; places popups at the bar element that opened them.
    property var anchorProvider: null
    property bool open: false
    // The end of the bar the popup opens at when its element isn't on the bar:
    // "left" or "right", which on a side bar mean its top and bottom.
    property string edge: "right"
    // The screen edge the bar sits on.
    readonly property string barPosition: appearance.barPosition
    // Decided by the bar profile of this bar's monitor.
    readonly property bool attached: PopupPlacement.attached(appearance)
    // Decided by the bar profile too: on a capsule the popup opens inside it.
    readonly property bool inside: PopupPlacement.inside(appearance)
    // The capsule's row in the bar window, which a popup inside sits right
    // past; null without a capsule.
    readonly property var capsule: anchorProvider && anchorProvider.capsulePlace ? {
        x: anchorProvider.x + anchorProvider.capsulePlace.x,
        y: anchorProvider.y + anchorProvider.capsulePlace.y,
        width: anchorProvider.capsulePlace.width,
        height: anchorProvider.capsulePlace.height
    } : null
    // The popup's own width; each popup sets it. The window is as wide, except
    // inside a capsule (PopupPlacement.width): there every popup but the big
    // panels is never narrower than the capsule, and 40 px wider while the
    // capsule's row is expanded again round it; a popup's contents fill
    // whatever width it gets.
    property real popupWidth: 300
    readonly property real fittedWidth: PopupPlacement.width({
        popup: popup,
        popupWidth: popupWidth,
        inside: inside && capsule !== null,
        rowExpanded: inside && appearance.capsuleRowExpanded === true,
        capsuleWidth: capsule !== null ? capsule.width : 0
    })
    // The width the surface is drawn at, room included: fittedWidth, or on
    // its way there while shown inside a capsule, on the capsule's spring,
    // so the popup grows and shrinks with the capsule round it and its
    // contents reflow as it goes. At once with reduce motion.
    property real drawnWidth: 0
    // While that width animates, the window holds the wider end, so it is
    // resized once instead of every frame; 0 lets it follow fittedWidth.
    property real heldWidth: 0
    // How much narrower than the window the surface is drawn now: it sits
    // centred in it, never past it (a growing spring overshoots).
    readonly property real widthSpare: Math.max(0, implicitWidth - drawnWidth)

    onFittedWidthChanged: {
        widening.stop();
        const spring = CapsuleMotion.springFor(appearance.motion, fittedWidth > drawnWidth);
        if (!inside || !shown || spring.duration <= 0) {
            heldWidth = 0;
            drawnWidth = fittedWidth;
            return;
        }
        heldWidth = Math.max(heldWidth, drawnWidth, fittedWidth);
        widening.duration = spring.duration;
        widening.easing.type = spring.easing;
        widening.easing.overshoot = spring.overshoot;
        widening.to = fittedWidth;
        widening.start();
    }

    Component.onCompleted: drawnWidth = fittedWidth

    NumberAnimation {
        id: widening

        target: frame
        property: "drawnWidth"
        onStopped: frame.heldWidth = 0
    }
    // Room around a floating surface inside the window.
    readonly property real inset: 12
    // How far the curved corners joining an attached popup to the bar reach.
    readonly property real joinRadius: 6
    // Where the window opens in the bar window.
    readonly property var placed: PopupPlacement.position({
        barPosition: barPosition,
        popupWidth: implicitWidth,
        popupHeight: implicitHeight,
        restingHeight: restingHeight,
        window: { width: barWindow.width, height: barWindow.height },
        thickness: appearance.barHeight,
        padding: appearance.horizontalPadding,
        radius: appearance.radius,
        spacing: appearance.spacing,
        attached: attached,
        inside: inside && capsule !== null,
        capsule: capsule,
        trigger: anchorProvider ? PopupPlacement.triggerSpan(barPosition, anchorProvider,
            anchorProvider.popupTrigger(popup)) : null,
        edge: edge,
        content: anchorProvider ? {
            x: anchorProvider.x,
            y: anchorProvider.y,
            width: anchorProvider.width,
            height: anchorProvider.height
        } : null
    })
    // The stretch of the bar the window spans, as plain numbers so that only a
    // real move is news to the bar.
    readonly property real placedStart: placed.start
    readonly property real placedEnd: placed.end
    readonly property var room: PopupPlacement.room({
        barPosition: barPosition,
        attached: attached,
        inside: inside,
        inset: inset,
        joinRadius: joinRadius
    })
    property alias reveal: surface.reveal
    // While a popup resizes itself in an animation it holds the window tall
    // enough for contents of this height (the larger end), so the window is
    // resized once instead of every frame; 0 lets it follow the surface.
    property real heldHeight: 0
    // The window's height without that hold.
    readonly property real restingHeight: surface.implicitHeight + room.top + room.bottom
    // The surface's size now, which a capsule grows round while the popup is
    // inside it; it follows a popup resizing itself, unlike the window.
    // Its width is where it is headed, not each frame on the way there: the
    // capsule springs there on its own.
    readonly property real surfaceWidth: fittedWidth - room.left - room.right
    readonly property real surfaceHeight: surface.height
    default property alias contents: surface.contents
    // Open and revealing: from the window's first frames on (PopupWarmUp),
    // so the reveal, and what the bar draws round the popup, start together
    // and smoothly.
    readonly property bool shown: warmUp.ready
    // Whether, while open, it holds a focus grab: takes the keyboard and
    // closes on a click outside. A notification inside the capsule holds one
    // only while its inline reply is written.
    property bool grabsFocus: true
    // Whether a click outside it and its bar closes it. When not (the
    // settings panel inside a capsule), that click only ends its focus grab,
    // so the keyboard goes where it was clicked; a press on it takes the grab
    // again, and with it the keyboard.
    property bool closesOnClickOutside: true
    // Its focus grab ended by a click outside while it stays open.
    property bool grabReleased: false
    // Closed from outside while still open: a click outside it and its bar,
    // another grab taking over, or its bar hiding.
    signal dismissed()

    // Mapped as soon as it opens, still transparent, so it has drawn its
    // first frames by the time the reveal starts.
    visible: open || reveal > 0
    onVisibleChanged: {
        if (!visible && open)
            dismissed();
    }
    anchor.window: barWindow
    anchor.rect.x: placed.x
    anchor.rect.y: placed.y
    color: "transparent"

    implicitWidth: Math.max(fittedWidth, heldWidth)
    implicitHeight: Math.max(restingHeight, heldHeight + surface.padding * 2 + room.top + room.bottom)

    PopupWarmUp {
        id: warmUp

        open: frame.open
        mapped: frame.backingWindowVisible
    }

    HyprlandFocusGrab {
        id: focusGrab

        windows: PopupGrab.windows(frame, frame.barWindow, focusGrab.active)
        // Not `visible`, which turns true before the popup has a surface: the
        // grab would start with nothing to hold, and never activate.
        active: frame.open && frame.backingWindowVisible && frame.grabsFocus && !frame.grabReleased
        onCleared: {
            if (frame.closesOnClickOutside)
                frame.dismissed();
            else
                frame.grabReleased = true;
        }
    }

    onOpenChanged: grabReleased = false

    // A press on it, once a click outside ended its grab, takes it again. It
    // only watches, so the press still reaches what is under it.
    Item {
        anchors.fill: parent
        z: 1

        PointHandler {
            enabled: frame.grabReleased
            acceptedButtons: Qt.AllButtons
            onActiveChanged: {
                if (active)
                    frame.grabReleased = false;
            }
        }
    }

    PopupSurface {
        id: surface

        // A window held taller than the surface keeps it against the bar, or
        // on a side bar where it would rest.
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: frame.barPosition === "bottom" ? undefined : parent.top
        anchors.bottom: frame.barPosition === "bottom" ? parent.bottom : undefined
        anchors.leftMargin: frame.room.left + frame.widthSpare / 2
        anchors.rightMargin: frame.room.right + frame.widthSpare / 2
        anchors.topMargin: frame.room.top + frame.placed.surfaceShift
        anchors.bottomMargin: frame.room.bottom
        height: implicitHeight
        barPosition: frame.barPosition
        open: frame.shown
        attached: frame.attached
        inside: frame.inside
        joinRadius: frame.joinRadius
        radius: frame.appearance.radius
        barOpacity: frame.appearance.barOpacity
        barBorder: frame.appearance.barBorder
        motion: frame.appearance.motion
    }
}
