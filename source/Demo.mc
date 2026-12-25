import Toybox.Application;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.WatchUi;

// Test hooks. The watch build keeps the (:live) no-ops. The test build (monkey.demo.jungle)
// swaps in the (:demo) versions, so that screenshots are reproducible and can be measured.
// It holds all the cases of a run (demo/DemoPreset.mc, written by tools/check.py) and walks
// through them by itself: one build and one start for the whole run.
module Demo {

    (:demo) var sCase = null;     // the case on screen: [id, flags (1 worst, 2 nice, 4 always-on, 8 live charts, 16 low power), options]
    (:demo) var sIndex = 0;
    (:demo) var sFrames = 0;      // frames drawn of this case
    (:demo) var sShownAt = 0;     // System.getTimer() when it reported itself
    (:demo) var sDone = false;

    (:demo) function current() {
        if (sCase == null) {
            sCase = DemoPreset.load(sIndex);
        }
        return sCase;
    }

    (:demo) function flag(bit) {
        return (current()[1] & bit) != 0;
    }

    // Option value for the test case, bypassing the stored settings.
    (:live) function config(key) {
        return null;
    }

    (:demo) function config(key) {
        var v = current()[2].get(Opt.KEYS[key]);
        return v != null ? v : Opt.DEFAULTS[key];
    }

    // A text option of the test case; null = none given.
    (:live) function text(key) {
        return null;
    }

    (:demo) function text(key) {
        return current()[2].get(key);
    }

    // Draw the always-on frame regardless of the display state.
    (:live) function aod() {
        return false;
    }

    (:demo) function aod() {
        return flag(4);
    }

    // The watch is in low power (asleep) regardless of its state.
    (:live) function sleeping() {
        return false;
    }

    (:demo) function sleeping() {
        return flag(16);
    }

    // Fixed values instead of what the watch reports; in a "worst" case the longest
    // plausible value everywhere and every status icon lit.
    (:live) function apply(d) {
    }

    (:demo) function apply(d) {
        d.hour = 10;
        d.min = 9;
        d.sec = 36;
        d.bodyBattery = 71;
        d.stress = 23;
        d.altitude = 182;
        d.temp = -3;
        d.wind = 4.0;
        d.condition = 1;  // partly cloudy
        d.precip = 40;
        d.sunrise = 7 * 3600 + 42 * 60;
        d.sunset = 15 * 3600 + 56 * 60;
        d.epoch = 1796544576;   // 2026-12-06 08:09:36 UTC
        d.utcShift = 7200;
        d.respiration = 14;
        d.climbed = 350.0;
        d.spo2 = 97;
        d.pressure = 1013;
        d.sensorTemp = 31;
        d.feelsLike = -7.0;
        d.humidity = 86;
        d.uv = 3.0;
        d.high = 2;
        d.low = -5;
        d.vo2run = 52;
        d.vo2bike = 48;
        d.weekRun = 24500.0;
        d.weekBike = 86000.0;
        d.hrZones = [95, 114, 133, 152, 171, 190];
        d.moveBar = 0;
        d.sleepMode = false;
        d.sleepFrom = null;
        d.sleepTo = null;
        if (flag(1)) {
            d.moveBar = 5;
            d.sleepMode = true;
            d.respiration = 28;
            d.climbed = 2850.0;
            d.spo2 = 100;
            d.pressure = 1034;
            d.sensorTemp = -12;
            d.feelsLike = -31.0;
            d.humidity = 100;
            d.uv = 11.0;
            d.high = -18;
            d.low = -27;
            d.vo2run = 78;
            d.vo2bike = 74;
            d.weekRun = 142200.0;
            d.weekBike = 412000.0;
            d.hour = 20;
            d.min = 8;
            d.sec = 58;
            d.heartRate = 188;
            d.bodyBattery = 100;
            d.stress = 100;
            d.steps = 25430;
            d.stepGoal = 41000;
            d.distance = 4220000;
            d.calories = 3250;
            d.floors = 120;
            d.floorGoal = 150;
            d.minutes = 1250;
            d.minuteGoal = 1500;
            d.recovery = 96;
            d.altitude = 4810;
            d.temp = -25;
            d.wind = 25.0;
            d.condition = 4;  // snow
            d.precip = 100;
            d.battery = 100.0;
            d.batteryDays = 28.0;
            d.notifications = 99;
            d.phoneConnected = false;
            d.doNotDisturb = true;
            d.alarms = 1;
        }
        if (flag(2)) {
            // a believable afternoon, for the pictures in the documentation
            d.heartRate = 72;
            d.steps = 8421;
            d.stepGoal = 10000;
            d.distance = 642000;
            d.calories = 1870;
            d.floors = 12;
            d.floorGoal = 15;
            d.minutes = 95;
            d.minuteGoal = 150;
            d.recovery = 18;
            d.battery = 78.0;
            d.batteryDays = 9.0;
            d.charging = false;
            d.notifications = 3;
            d.alarms = 0;
            d.phoneConnected = true;
            d.doNotDisturb = false;
        }
        // single values a case may set: no readings at all, the charge, the hour, every status at once
        if (current()[2].get("missing") != null) {
            d.heartRate = null;
            d.recovery = null;
            d.precip = null;
            d.humidity = null;
            d.uv = null;
        }
        var battery = current()[2].get("battery");
        if (battery != null) {
            d.battery = battery;
            d.charging = false;
        }
        var hour = current()[2].get("hour");
        if (hour != null) {
            d.hour = hour;
        }
        if (current()[2].get("status") != null) {
            d.phoneConnected = false;
            d.doNotDisturb = true;
            d.alarms = 1;
            d.moveBar = 3;
        }
    }

    // The date text: fixed, so that the pictures do not change from day to day.
    // parts = [weekday, day, month, number of the month]
    (:live) function date(parts) {
        return parts;
    }

    (:demo) function date(parts) {
        return flag(1) ? ["WED", 28, "MAY", 5] : ["SUN", 6, "DEC", 12];
    }

    // [values, goals of the days or chance of rain of the hours] for a chart metric; null = read
    // the watch (in a "live" case too, so that the loaders run on the simulator's history).
    (:live) function chart(type) {
        return null;
    }

    (:demo) function chart(type) {
        if (flag(8)) {
            return null;
        }
        var worst = flag(1);
        if (type == Chart.FORECAST) {
            var temps = [-3, -3, -2, -1, 0, 1, 1, 0, -1, -2, -4, -5];
            if (worst) {
                for (var h = 0; h < temps.size(); h++) {
                    temps[h] = temps[h] - 20;
                }
            }
            return [temps, [40, 40, 60, 80, 90, 70, 50, 30, 20, 10, 10, 0]];
        }
        // smallest and largest value per metric, in Chart's enum order: usual, then longest plausible
        var lo = [58, 22, 8, 0, 160, 1004, 24, 88, 0, 0, 0, 0];
        var hi = [128, 96, 88, 12400, 420, 1021, 33, 99, 24, 3250, 12.4, 95];
        if (worst) {
            lo = [112, 100, 100, 0, 4350, 1004, -18, 100, 0, 0, 0, 0];
            hi = [188, 100, 100, 25430, 4810, 1021, -11, 100, 120, 3250, 142.2, 250];
        }
        var from = lo[type];
        var size = hi[type] - from;
        if (from == 0) {
            var days = [0.6, 0.92, 0.38, 1.0, 0.76, 0.51, 0.62];
            var goal = size * 0.7;
            for (var j = 0; j < 7; j++) {
                days[j] = days[j] * size;
            }
            return [days, [goal, goal, goal, goal, goal, goal, goal]];
        }
        var vals = new [32];
        for (var i = 0; i < 32; i++) {
            var wave = Math.sin(i * 0.55);
            vals[i] = from + size * (0.75 * (wave < 0 ? -wave : wave) + (i % 5) * 0.06);
        }
        vals[11] = null;   // a gap, as when the watch was off the wrist
        vals[12] = null;
        return [vals, null];
    }

    // Called at the end of every frame. The third frame of a case tells tools/check.py that
    // the case is on screen (the frame before it is, with every chart loaded) and the memory
    // in use; DemoPreset.HOLD ms later the next case takes over.
    (:live) function ready() {
    }

    (:demo) function ready() {
        if (sDone) {
            return;
        }
        sFrames++;
        if (sFrames == 3) {
            var stats = System.getSystemStats();
            System.println("DOBA-DEMO " + current()[0] + " mem=" + stats.usedMemory + "/" + stats.totalMemory);
            sShownAt = System.getTimer();
        } else if (sFrames > 3
                && System.getTimer() - sShownAt >= (sIndex == 0 ? DemoPreset.FIRST_HOLD : DemoPreset.HOLD)) {
            var next = DemoPreset.load(sIndex + 1);
            if (next == null) {
                sDone = true;
                System.println("DOBA-DEMO-END");
                return;
            }
            System.println("DOBA-DEMO-NEXT");
            sIndex++;
            sCase = next;
            sFrames = 0;
            var app = Application.getApp() as DobaApp;
            if (app.mFace != null) {
                app.mFace.onNewSettings();
            }
        }
        WatchUi.requestUpdate();   // do not wait for the next second
    }
}
