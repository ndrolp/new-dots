import QtQuick
import QtTest
import "../components/widgets/MediaDesktop.js" as MediaDesktop

// The interactive Media desktop widget: where along its progress line a press
// or drag seeks to, and how the player is moved there.
TestCase {
    name: "MediaDesktop"

    function test_aPressAlongTheLineSeeksToThatShareOfTheTrack() {
        compare(MediaDesktop.seekFraction(0, 200), 0);
        compare(MediaDesktop.seekFraction(50, 200), 0.25);
        compare(MediaDesktop.seekFraction(200, 200), 1);
    }

    // Dragging past either end holds at the start or the end of the track.
    function test_aDragPastTheLineHoldsAtItsEnds() {
        compare(MediaDesktop.seekFraction(-30, 200), 0);
        compare(MediaDesktop.seekFraction(260, 200), 1);
    }

    function test_aLineWithNoWidthSeeksToTheStart() {
        compare(MediaDesktop.seekFraction(10, 0), 0);
    }

    // A seek within a 200 s track, from 50 s: a player that takes a position
    // is set to it; one that doesn't is moved by an offset (Mpris).
    function test_aSeekSetsThePositionOrMovesByAnOffset_data() {
        return [
            { tag: "taking a position", target: 120, positionSupported: true,
                seek: { position: 120, offset: null } },
            { tag: "by an offset", target: 120, positionSupported: false,
                seek: { position: 120, offset: 70 } },
            { tag: "backwards by an offset", target: 20, positionSupported: false,
                seek: { position: 20, offset: -30 } },
            { tag: "past the end", target: 260, positionSupported: true,
                seek: { position: 200, offset: null } },
            { tag: "before the start, by an offset", target: -10, positionSupported: false,
                seek: { position: 0, offset: -50 } }
        ];
    }

    function test_aSeekSetsThePositionOrMovesByAnOffset(data) {
        compare(MediaDesktop.seek(data.target, { length: 200, positionSupported: data.positionSupported }, 50),
            data.seek);
    }
}
