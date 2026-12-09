import QtQuick
import QtTest
import "../components/widgets/BatteryDesktop.js" as BatteryDesktop

// The Battery desktop widget: whether it shows, and what it says about the
// charge, its state, the time to full or to empty and the power profile.
TestCase {
    name: "BatteryDesktop"

    // UPower's UPowerDeviceState and PowerProfile, as plain numbers.
    readonly property var states: ({
        Unknown: 0, Charging: 1, Discharging: 2, Empty: 3, FullyCharged: 4,
        PendingCharge: 5, PendingDischarge: 6
    })
    readonly property var profiles: ({ PowerSaver: 0, Balanced: 1, Performance: 2 })

    function battery(fields) {
        return Object.assign({ isPresent: true, percentage: 0.84, state: states.Discharging,
            timeToEmpty: 12000, timeToFull: 0 }, fields);
    }

    function test_itShowsOnlyWithABattery_data() {
        return [
            { tag: "a battery", battery: battery({}), shown: true },
            { tag: "no display device", battery: null, shown: false },
            { tag: "a display device without a battery", battery: battery({ isPresent: false }), shown: false }
        ];
    }

    function test_itShowsOnlyWithABattery(data) {
        compare(BatteryDesktop.shown(data.battery), data.shown);
    }

    function test_itShowsTheChargeAndWhetherItCharges_data() {
        return [
            { tag: "discharging", battery: battery({}), charge: "84%", state: "Discharging" },
            { tag: "charging", battery: battery({ state: states.Charging, percentage: 0.315 }),
                charge: "32%", state: "Charging" },
            { tag: "full", battery: battery({ state: states.FullyCharged, percentage: 1 }),
                charge: "100%", state: "Fully charged" }
        ];
    }

    function test_itShowsTheChargeAndWhetherItCharges(data) {
        const look = BatteryDesktop.look(data.battery, states, profiles.Balanced, profiles);

        compare(look.charge, data.charge);
        compare(look.state, data.state);
    }

    function test_itShowsTheTimeToFullOrToEmpty_data() {
        return [
            { tag: "discharging", battery: battery({ timeToEmpty: 12000 }), time: "3 h 20 m left" },
            { tag: "under an hour left", battery: battery({ timeToEmpty: 2700 }), time: "45 m left" },
            { tag: "charging", battery: battery({ state: states.Charging, timeToFull: 4200 }),
                time: "1 h 10 m to full" },
            { tag: "discharging, no estimate yet", battery: battery({ timeToEmpty: 0 }), time: "Calculating" },
            { tag: "charging, no estimate yet", battery: battery({ state: states.Charging, timeToFull: 0 }),
                time: "Calculating" },
            { tag: "full", battery: battery({ state: states.FullyCharged, percentage: 1 }), time: "" },
            { tag: "held by a charge limit", battery: battery({ state: states.PendingCharge }), time: "" }
        ];
    }

    function test_itShowsTheTimeToFullOrToEmpty(data) {
        compare(BatteryDesktop.look(data.battery, states, profiles.Balanced, profiles).time, data.time);
    }

    function test_itShowsThePowerProfile_data() {
        return [
            { tag: "power saver", profile: profiles.PowerSaver, label: "Power saver" },
            { tag: "balanced", profile: profiles.Balanced, label: "Balanced" },
            { tag: "performance", profile: profiles.Performance, label: "Performance" }
        ];
    }

    function test_itShowsThePowerProfile(data) {
        compare(BatteryDesktop.look(battery({}), states, data.profile, profiles).profile, data.label);
    }

    function test_itShowsNoPowerProfileWithoutPowerProfilesDaemon() {
        compare(BatteryDesktop.look(battery({}), states, null, profiles).profile, "");
    }
}
