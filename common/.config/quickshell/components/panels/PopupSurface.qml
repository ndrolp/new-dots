import QtQuick
import QtQuick.Shapes
import "../../config" as Config
import "../BarPosition.js" as BarPosition
import "../bar/CapsuleMotion.js" as CapsuleMotion
import "PopupOutline.js" as PopupOutline
import "PopupPlacement.js" as PopupPlacement
import "PopupTab.js" as PopupTab

// The surface a popup draws on, its contents inset by the padding. Floating,
// it is one flat card with a hairline border and no shadow, opening with a
// fade and a short slide away from the bar. Attached, it hangs from the bar with
// no border unless the bar border is on: square corners against it, small curved corners joining it to the
// bar, round corners away from it, unfolding away from the bar with its contents
// fading in after. Inside a capsule it draws only its contents, since the
// capsule is drawn round it, and they crossfade on the capsule's timings: its
// reveal runs as long as the capsule's spring, evenly, and its contents look
// as CapsuleMotion.contents has them that far in (fading and growing in from
// 0.95 a third of the way into the spring; fading and shrinking out at once). Any window can host it; hide the window
// while reveal is 0. It takes no appearance, so the host passes in its motion settings. Closing, it
// ignores input while the animation runs. Tabbed, it grows out of its bar
// element's pill (PopupTab.js): a neck as wide as the pill, `joinRadius` deep
// towards the bar past the surface, flares into the surface, painted in the
// pill's color and outlined when the pill is; it unfolds from the pill as an
// attached one does.
Rectangle {
    id: surface

    property bool open: false
    // Appearance.motion (durations and easing), as the host has it.
    required property var motion
    // The screen edge the bar sits on; the surface opens away from it.
    property string barPosition: "top"
    // Hangs from the bar instead of floating clear of it.
    property bool attached: false
    // Sits inside a capsule, which is drawn round it: no fill or border of its
    // own, and its contents fade in where they rest.
    property bool inside: false
    // Grows out of a pill: { neck: { start, end } along the surface, color,
    // border, hangs }, or null. Hanging from it, it is drawn as an attached
    // surface, in the pill's color and line; flaring, with a neck.
    property var tab: null
    readonly property bool flares: tab !== null && !tab.hangs
    // Drawn with an attached surface's outline.
    readonly property bool hangs: attached || (tab !== null && tab.hangs)
    // Unfolds from the bar, attached or tabbed, instead of sliding in.
    readonly property bool unfolds: attached || tab !== null
    readonly property real surfaceDepth: BarPosition.sideBar(barPosition) ? width : height
    // The host may paint a floating surface in its own colors.
    property color fillColor: theme.surface
    property color borderColor: theme.border
    // The bar border is on: an attached surface carries the bar's hairline on
    // round itself, leaving out the side against the bar.
    property bool barBorder: false
    // The bar's opacity, 0 to 100 as the bar profile keeps it. An attached
    // surface is painted in the bar's own color and opacity, so it looks like
    // part of the bar.
    property real barOpacity: 100
    readonly property color attachedColor: Qt.rgba(theme.background.r, theme.background.g,
        theme.background.b, barOpacity / 100)
    // How far the curved corners joining an attached surface to the bar reach
    // out beside it.
    property real joinRadius: 6
    // How far the contents are inset from the border.
    property real padding: 12
    // 0 while closed, 1 once open; animates in between.
    property real reveal: open ? 1 : 0
    readonly property int revealDuration: revealDurationTo(open ? 1 : 0)
    // Inside a capsule it reveals at an even pace, so `reveal` is how far in
    // time it is into the capsule's spring.
    readonly property int revealEasing: inside ? Easing.Linear : motion.easing
    // How the contents of a surface inside a capsule look now, { opacity,
    // scale }: `reveal` as ms into the capsule's expanding spring opening, or
    // its collapsing one closing (CapsuleMotion.contents).
    readonly property var insideLook: inside
        ? CapsuleMotion.contents(motion, open ? reveal * motion.capsule.expand.duration
            : (1 - reveal) * motion.capsule.collapse.duration, open)
        : { opacity: 1, scale: 1 }
    readonly property real contentsScale: insideLook.scale
    // How far towards the bar a floating surface starts sliding from.
    readonly property real revealOffset: 8
    // How far an attached surface has unfolded, measured from the bar.
    readonly property real unfolded: flares ? Math.max(0, tabUnfolded - joinRadius)
        : surfaceDepth * (unfolds ? reveal : 1)
    // How far a tabbed surface has unfolded from the pill, its neck included.
    readonly property real tabUnfolded: (surfaceDepth + joinRadius) * reveal
    readonly property var tabBody: !flares ? null : {
        barPosition: barPosition,
        width: width,
        height: height,
        length: BarPosition.sideBar(barPosition) ? height : width,
        unfolded: tabUnfolded,
        neck: tab.neck,
        radius: radius,
        joinRadius: joinRadius
    }
    // The part of the surface that has unfolded.
    readonly property var unfoldedArea: PopupOutline.unfoldedArea({
        barPosition: barPosition,
        width: width,
        height: height,
        unfolded: unfolded
    })
    // Where in the reveal an attached surface's contents start fading in.
    readonly property real contentsDelay: 0.4
    default property alias contents: content.data

    // Off while closing, so a fast second click reaches nothing.
    enabled: open
    implicitHeight: content.height + padding * 2
    color: unfolds || inside ? "transparent" : fillColor
    border.color: borderColor
    border.width: unfolds || inside ? 0 : 1
    radius: theme.radius
    opacity: unfolds || inside ? 1 : reveal
    transform: Translate {
        readonly property var offset: PopupPlacement.towardsBar(surface.barPosition,
            surface.unfolds || surface.inside ? 0 : surface.revealOffset * (1 - surface.reveal))

        x: offset.x
        y: offset.y
    }

    // How long revealing to `to` (1 opening, 0 closing) takes: inside a
    // capsule, its expanding or collapsing spring.
    function revealDurationTo(to) {
        if (inside)
            return to > 0 ? motion.capsule.expand.duration : motion.capsule.collapse.duration;
        return unfolds ? motion.medium : motion.short;
    }

    Behavior on reveal {
        id: revealBehavior

        NumberAnimation {
            // From the value it heads to, set before the animation starts,
            // not `open`, which may not have reached every binding yet.
            duration: surface.revealDurationTo(revealBehavior.targetValue)
            easing.type: surface.revealEasing
        }
    }

    Config.Theme {
        id: theme
    }

    // The attached outline, drawn as a Shape so it reshapes on the GPU each
    // frame it unfolds or resizes instead of repainting a raster canvas.
    Shape {
        id: outline

        readonly property var path: PopupOutline.attachedPath({
            barPosition: surface.barPosition,
            width: surface.width,
            height: surface.height,
            unfolded: surface.unfolded,
            radius: surface.radius,
            joinRadius: surface.joinRadius
        })

        x: path.x
        y: path.y
        width: path.width
        height: path.height
        visible: surface.hangs && surface.unfolded > 0
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: surface.tab ? surface.tab.color : surface.attachedColor
            strokeWidth: -1
            startX: outline.path.start.x
            startY: outline.path.start.y

            PathLine { x: outline.path.parts.barSide.x; y: outline.path.parts.barSide.y }
            PathQuad {
                x: outline.path.parts.endJoin.x; y: outline.path.parts.endJoin.y
                controlX: outline.path.parts.endJoin.controlX; controlY: outline.path.parts.endJoin.controlY
            }
            PathLine { x: outline.path.parts.endSide.x; y: outline.path.parts.endSide.y }
            PathQuad {
                x: outline.path.parts.endCorner.x; y: outline.path.parts.endCorner.y
                controlX: outline.path.parts.endCorner.controlX; controlY: outline.path.parts.endCorner.controlY
            }
            PathLine { x: outline.path.parts.farSide.x; y: outline.path.parts.farSide.y }
            PathQuad {
                x: outline.path.parts.startCorner.x; y: outline.path.parts.startCorner.y
                controlX: outline.path.parts.startCorner.controlX; controlY: outline.path.parts.startCorner.controlY
            }
            PathLine { x: outline.path.parts.startSide.x; y: outline.path.parts.startSide.y }
            PathQuad {
                x: outline.path.parts.startJoin.x; y: outline.path.parts.startJoin.y
                controlX: outline.path.parts.startJoin.controlX; controlY: outline.path.parts.startJoin.controlY
            }
        }
    }

    // The bar border round an attached surface.
    Shape {
        id: attachedBorder

        readonly property var path: PopupOutline.attachedBorder({
            barPosition: surface.barPosition,
            width: surface.width,
            height: surface.height,
            unfolded: surface.unfolded,
            radius: surface.radius,
            joinRadius: surface.joinRadius
        })

        x: path.x
        y: path.y
        width: path.width
        height: path.height
        visible: surface.hangs && (surface.tab ? surface.tab.border : surface.barBorder)
            && surface.unfolded > 0
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: "transparent"
            strokeColor: surface.borderColor
            strokeWidth: 1
            capStyle: ShapePath.FlatCap
            startX: attachedBorder.path.start.x
            startY: attachedBorder.path.start.y

            PathQuad {
                x: attachedBorder.path.parts.endJoin.x; y: attachedBorder.path.parts.endJoin.y
                controlX: attachedBorder.path.parts.endJoin.controlX; controlY: attachedBorder.path.parts.endJoin.controlY
            }
            PathLine { x: attachedBorder.path.parts.endSide.x; y: attachedBorder.path.parts.endSide.y }
            PathQuad {
                x: attachedBorder.path.parts.endCorner.x; y: attachedBorder.path.parts.endCorner.y
                controlX: attachedBorder.path.parts.endCorner.controlX; controlY: attachedBorder.path.parts.endCorner.controlY
            }
            PathLine { x: attachedBorder.path.parts.farSide.x; y: attachedBorder.path.parts.farSide.y }
            PathQuad {
                x: attachedBorder.path.parts.startCorner.x; y: attachedBorder.path.parts.startCorner.y
                controlX: attachedBorder.path.parts.startCorner.controlX; controlY: attachedBorder.path.parts.startCorner.controlY
            }
            PathLine { x: attachedBorder.path.parts.startSide.x; y: attachedBorder.path.parts.startSide.y }
            PathQuad {
                x: attachedBorder.path.parts.startJoin.x; y: attachedBorder.path.parts.startJoin.y
                controlX: attachedBorder.path.parts.startJoin.controlX; controlY: attachedBorder.path.parts.startJoin.controlY
            }
        }
    }

    // A tabbed surface's outline, neck included, and its line.
    Shape {
        id: tabOutline

        readonly property var path: surface.tabBody ? PopupTab.bodyPath(surface.tabBody) : null

        x: path ? path.x : 0
        y: path ? path.y : 0
        width: path ? path.width : 0
        height: path ? path.height : 0
        visible: path !== null && surface.tabUnfolded > 0
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: surface.tab ? surface.tab.color : "transparent"
            strokeWidth: -1

            PathSvg {
                path: tabOutline.path ? PopupTab.svg(tabOutline.path) : ""
            }
        }

        ShapePath {
            fillColor: "transparent"
            strokeColor: surface.tab && surface.tab.border ? surface.borderColor : "transparent"
            strokeWidth: 1
            capStyle: ShapePath.FlatCap

            PathSvg {
                path: surface.tabBody ? PopupTab.svg(PopupTab.bodyBorder(surface.tabBody)) : ""
            }
        }
    }

    // Shows only what has unfolded of an attached or tabbed surface.
    Item {
        id: unfoldedPart

        x: surface.unfoldedArea.x
        y: surface.unfoldedArea.y
        width: surface.unfoldedArea.width
        height: surface.unfoldedArea.height
        clip: surface.unfolds

        // Stays where it rests in the surface, whatever part has unfolded.
        Item {
            id: content

            x: surface.padding - unfoldedPart.x
            y: surface.padding - unfoldedPart.y
            width: surface.width - surface.padding * 2
            height: childrenRect.height
            opacity: surface.unfolds
                ? Math.max(0, (surface.reveal - surface.contentsDelay) / (1 - surface.contentsDelay))
                : surface.insideLook.opacity
            scale: surface.insideLook.scale
        }
    }
}
