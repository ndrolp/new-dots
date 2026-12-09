import QtQuick
import QtTest
import "../components/widgets" as Widgets
import "../components/widgets/SystemDesktop.js" as SystemDesktop
import "../config/DesktopWidgetsModel.js" as DesktopWidgetsModel
import "../config" as Config

// The System desktop widget: a tile per metric in its own colour, yellow
// while busy and red while high, with the uptime above and the load and swap
// below; a GPU tile only where one is read.
TestCase {
    name: "SystemDesktop"
    width: 400
    height: 400
    visible: true
    when: windowShown

    Config.Theme {
        id: theme
    }

    function test_aMetricIsBusyFromThreeQuartersAndHighFromNineTenths() {
        compare([0, 0.74, 0.75, 0.89, 0.9, 1].map(SystemDesktop.level),
            ["ok", "ok", "busy", "busy", "high", "high"]);
        compare(SystemDesktop.levelColor(0.2, theme.blue, theme), theme.blue);
        compare(SystemDesktop.levelColor(0.8, theme.blue, theme), theme.yellow);
        compare(SystemDesktop.levelColor(0.95, theme.blue, theme), theme.red);
    }

    function test_aTemperatureIsReadFromCoolToHot() {
        compare(SystemDesktop.temperatureFraction(20), 0);
        compare(SystemDesktop.temperatureFraction(62.5), 0.5);
        compare(SystemDesktop.temperatureFraction(120), 1);
    }

    function test_theLoadIsShownAgainstTheCores() {
        compare(SystemDesktop.loadText("2.00 / 1.50 / 1.00", 8), "load 2.00 · 25%");
        compare(SystemDesktop.loadText("0.52 / 0.40 / 0.31", 0), "load 0.52");
        compare(SystemDesktop.loadText("", 8), "load 0.00 · 0%");
    }

    function test_swapShowsOnlyWhileSomeIsUsed() {
        compare(SystemDesktop.swapText(0, 4), "");
        compare(SystemDesktop.swapText(1.24, 4), "swap 1.2 GiB");
        compare(SystemDesktop.swapText(1, 0), "");
        compare(SystemDesktop.gibText(7.24, 31), "7.2 / 31.0 GiB");
    }

    Component {
        id: widgetComponent

        Item {
            id: area

            property real gpuUsage: -1
            property real cpuUsage: 30
            readonly property QtObject monitor: QtObject {
                property real cpuUsage: area.cpuUsage
                property real memoryUsage: 50
                property real memoryUsedGiB: 8
                property real memoryTotalGiB: 16
                property real temperature: 45
                property string loadAverage: "2.00 / 1.00 / 0.50"
                property int cpuCores: 8
                property real swapUsedGiB: 0
                property real swapTotalGiB: 4
                property var cpuHistory: [10, 20, 30]
                property var memoryHistory: [50, 50]
                property var temperatureHistory: [44, 45]
                property real gpuUsage: area.gpuUsage
                property real gpuTemperature: 50

                function formatUptime() {
                    return "3h 12m";
                }
            }
            property var desktop: {
                const widgets = DesktopWidgetsModel.completeDesktopWidgets({});
                widgets.system.enabled = true;
                return widgets;
            }
            property alias card: card

            width: 400
            height: 400

            Widgets.DesktopStack {
                id: stack

                desktop: area.desktop
            }

            Widgets.SystemDesktopWidget {
                id: card

                appearance: ({ textSize: 14, radius: 12, motion: { long: 0 } })
                desktop: area.desktop
                stack: stack
                systemMonitor: area.monitor
            }
        }
    }

    function make(properties) {
        return createTemporaryObject(widgetComponent, this, properties || {});
    }

    function texts(item) {
        let found = [];
        for (let index = 0; index < item.children.length; index++) {
            const child = item.children[index];
            if (!child.visible)
                continue;
            if (typeof child.text === "string" && child.font !== undefined)
                found.push(child.text);
            found = found.concat(texts(child));
        }
        return found;
    }

    function tiles(item) {
        let found = [];
        for (let index = 0; index < item.children.length; index++) {
            const child = item.children[index];
            if (child.baseColor !== undefined)
                found.push(child);
            found = found.concat(tiles(child));
        }
        return found;
    }

    function test_itShowsEachMetricWithItsDetails() {
        const shown = texts(make().card);

        for (const text of ["󰔟  up 3h 12m", "󰻠  CPU", "30%", "8 cores", "󰍛  RAM", "50%",
                "8.0 / 16.0 GiB", "󰔏  TEMP", "45°C", "load 2.00 · 25%"])
            verify(shown.indexOf(text) !== -1, text + " is shown");
        verify(shown.indexOf("󰢮  GPU") === -1, "no GPU tile without a GPU");
    }

    function test_withoutAGpuTheTemperatureTakesTheWholeRow() {
        const [cpu, memory, temperature] = tiles(make().card);

        compare(cpu.width, memory.width);
        verify(temperature.width > cpu.width * 2);
    }

    function test_aGpuGetsItsOwnTileBesideTheTemperature() {
        const built = make({ gpuUsage: 40 });
        const [cpu, memory, temperature, gpu] = tiles(built.card);

        verify(gpu.visible);
        compare(temperature.width, cpu.width);
        verify(texts(built.card).indexOf("󰢮  GPU") !== -1);
    }

    function test_aBusyMetricTurnsItsTileYellowThenRed() {
        const built = make();
        const cpu = tiles(built.card)[0];

        compare(cpu.tint, theme.blue);
        built.cpuUsage = 80;
        tryCompare(cpu, "tint", theme.yellow);
        built.cpuUsage = 95;
        tryCompare(cpu, "tint", theme.red);
    }
}
