import QtQuick
import QtTest
import "../components/bar" as Bar
import "../config" as Config

// What the Cava bar element draws from the frame the shared cava prints: its
// own bar count, bar width and color, and as wide as those bars.
TestCase {
    name: "CavaBars"
    width: 400
    height: 400
    visible: true
    when: windowShown

    Config.Theme {
        id: theme
    }

    Component {
        id: cavaBars

        Bar.CavaBars {
            height: 20
        }
    }

    Component {
        id: sideCavaBars

        Bar.CavaBars {
            width: 20
        }
    }

    function bars(properties) {
        return createTemporaryObject(cavaBars, this, properties);
    }

    function drawn(item) {
        const found = [];
        for (let i = 0; i < item.children.length; i++) {
            if (item.children[i] instanceof Rectangle)
                found.push(item.children[i]);
        }
        return found;
    }

    function test_itIsAsWideAsItsBarsOnePixelApart() {
        compare(bars({ barCount: 12, barWidth: 3 }).implicitWidth, 47);
        compare(bars({ barCount: 6, barWidth: 1 }).implicitWidth, 11);
        compare(bars({ barCount: 32, barWidth: 8 }).implicitWidth, 287);
    }

    function test_itDrawsItsOwnBarCountFromALargerFrame() {
        const item = bars({ barCount: 2, frame: [0, 0.5, 1, 0.25] });

        compare(item.heights, [0.5, 1]);
        compare(drawn(item).length, 2);
    }

    function test_withoutAFrameItsBarsAreFlat() {
        compare(bars({ barCount: 3, frame: [] }).heights, [0, 0, 0]);
    }

    function test_itsColorIsTheThemeColorItNames() {
        const item = bars({ barCount: 2, colorName: "red" });

        compare(item.color, theme.red);
        compare(drawn(item)[0].color, theme.red);
        compare(bars({ barCount: 2 }).color, theme.blue);
    }

    function sideBars(properties) {
        return createTemporaryObject(sideCavaBars, this, Object.assign({
            barCount: 3, barWidth: 2, barPosition: "left", frame: [0.5, 1, 0]
        }, properties));
    }

    function test_onATopOrBottomBarItsBarsRiseFromTheBottom() {
        const item = bars({ barCount: 2, barWidth: 2, barPosition: "bottom", frame: [0.5, 1] });
        const [first, second] = drawn(item);

        compare([first.x, first.y, first.width, first.height], [0, 10, 2, 10]);
        compare([second.x, second.y, second.width, second.height], [3, 0, 2, 20]);
    }

    function test_onASideBarItIsAsLongAsItsBarsOnePixelApart() {
        const item = sideBars({ barCount: 12, barWidth: 3 });

        compare(item.implicitHeight, 47);
        compare(item.implicitWidth, 0);
    }

    function test_onALeftBarItsBarsGrowFromTheLeft() {
        const [first, second, third] = drawn(sideBars());

        compare([first.x, first.y, first.width, first.height], [0, 0, 10, 2]);
        compare([second.x, second.y, second.width, second.height], [0, 3, 20, 2]);
        compare(third.y, 6);
    }

    function test_onARightBarItsBarsGrowFromTheRight() {
        const [first, second] = drawn(sideBars({ barPosition: "right" }));

        compare([first.x, first.width], [10, 10]);
        compare([second.x, second.width], [0, 20]);
    }

    function test_flatBarsLeaveAThinLineAcrossToo() {
        compare(drawn(sideBars())[2].width, 2);
    }

    function test_whiteBarsArePureWhiteWhateverTheTheme() {
        const item = bars({ barCount: 4, barWidth: 2, colorName: "white" });

        verify(Qt.colorEqual(item.color, "#ffffff"));
        verify(Qt.colorEqual(drawn(item)[0].color, "#ffffff"));
    }

    function test_theGapBetweenBarsCanBeWidened() {
        const item = bars({ barCount: 4, barWidth: 10, gap: 2 });

        compare(item.implicitWidth, 46);
        compare(drawn(item)[1].x, 12);
    }

    function painted(item) {
        return drawn(item).map(bar => {
            const fill = bar.children.find(child => child.objectName === "barProgress");
            return fill.visible ? fill.width : 0;
        });
    }

    function test_withoutProgressNoBarIsPainted() {
        compare(painted(bars({ width: 40, barCount: 4, barWidth: 8, gap: 2 })), [0, 0, 0, 0]);
    }

    function test_progressPaintsTheBarsUpToThePlayedFractionSplittingOne() {
        // Bars at 0, 10, 20, 30, each 8 wide; half of 38 is 19.
        const item = bars({ width: 38, barCount: 4, barWidth: 8, gap: 2, progress: 0.5 });

        compare(painted(item), [8, 8, 0, 0]);
        item.progress = 0.25;
        compare(painted(item), [8, 0, 0, 0]);
        item.progress = 0.2;
        compare(painted(item), [7.6, 0, 0, 0]);
        item.progress = 1;
        compare(painted(item), [8, 8, 8, 8]);
    }

    function test_theProgressHasItsOwnColor() {
        const item = bars({ width: 38, barCount: 4, barWidth: 8, gap: 2, progress: 1,
            colorName: "white", progressColorName: "red" });
        const fill = drawn(item)[0].children.find(child => child.objectName === "barProgress");

        compare(fill.color, theme.red);
        compare(item.progressColor, theme.red);
        compare(bars({ barCount: 2 }).progressColor, theme.accent);
    }

    function test_aSoftEdgeBlendsTheColorsAcrossBarsInsteadOfSplittingOne() {
        // Bars centered at 4, 14, 24, 34; the edge at 19 blends over 20px.
        const item = bars({ width: 38, barCount: 4, barWidth: 8, gap: 2, progress: 0.5,
            colorName: "white", progressColorName: "red", progressSoftness: 20 });
        const [first, second, third, fourth] = drawn(item);

        compare(painted(item), [0, 0, 0, 0]);
        verify(Qt.colorEqual(first.color, theme.red));
        compare(second.played, 0.75);
        compare(third.played, 0.25);
        verify(Qt.colorEqual(fourth.color, "#ffffff"));
    }

    function test_aSoftProgressFadesOutWhereItWas() {
        const item = bars({ width: 38, barCount: 4, barWidth: 8, gap: 2, progress: 0.5,
            progressSoftness: 20 });

        item.progress = -1;
        compare(item.edgeX, 19);
        tryCompare(item, "progressStrength", 0);
        compare(drawn(item)[0].played, 0);
    }
}
