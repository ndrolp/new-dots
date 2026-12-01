import QtQuick
import QtTest
import "../components/widgets/NetworkGraph.js" as NetworkGraph

// The Network desktop widget's graph: a rolling minute of rates, one shared
// scale for download and upload, the newest sample on the right edge.
TestCase {
    name: "NetworkGraph"

    function test_samplesRollOffTheFrontOnceTheHistoryIsFull() {
        let history = [];
        for (let rate = 1; rate <= 5; rate++)
            history = NetworkGraph.pushSample(history, rate, 3);
        compare(history, [3, 4, 5]);
    }

    function test_aNegativeOrMissingRateCountsAsZero() {
        compare(NetworkGraph.pushSample([1], -5, 3), [1, 0]);
        compare(NetworkGraph.pushSample(undefined, undefined, 3), [0]);
    }

    function test_bothLinesShareTheBusiestSampleAsTheirScale() {
        compare(NetworkGraph.peak([100000, 200000], [300000]), 300000);
    }

    function test_anIdleConnectionStillHasAMinimumScale() {
        compare(NetworkGraph.peak([10, 20], [5]), NetworkGraph.minimumPeak);
        compare(NetworkGraph.peak([], []), NetworkGraph.minimumPeak);
    }

    function test_theNewestSampleSitsOnTheRightEdge() {
        const line = NetworkGraph.points([0, 50, 100], 5, 100, 40, 20);
        compare(line.length, 3);
        compare(line[2], { x: 40, y: 0 });
        compare(line[1], { x: 30, y: 10 });
        compare(line[0], { x: 20, y: 20 });
    }

    function test_aFullHistorySpansTheWholeWidth() {
        const line = NetworkGraph.points([0, 0, 0], 3, 100, 40, 20);
        compare(line[0].x, 0);
        compare(line[2].x, 40);
    }

    function test_ratesAboveTheScaleAreClippedToTheTop() {
        compare(NetworkGraph.points([500], 3, 100, 40, 20)[0].y, 0);
    }

    function test_anEmptyHistoryDrawsNothing() {
        compare(NetworkGraph.points([], 3, 100, 40, 20), []);
    }
}
