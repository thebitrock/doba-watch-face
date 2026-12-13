import Toybox.Complications;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.WatchUi;

// The metrics a data slot can show: value, icon, colour and the widget a press-and-hold opens.
// The enum order is the order of the "fields" list in tools/options.json: only ever append.
module Fields {

    enum {
        HR, BODY, STRESS, STEPS, DIST, KCAL, FLOORS, MINS, RECOVERY, ALT, WIND, RAIN, NOTIF, BATT,
        RESP, SPO2, VO2_RUN, VO2_BIKE, WEEK_RUN, WEEK_BIKE, PRESSURE, SENSOR_TEMP, FEELS, HUMIDITY, UV,
        HILO, SUN, MOON, ZONE2, ALARMS, CLIMBED, WEEK, EMPTY
    }

    const C_RED = 0xFF3B30;
    const C_BLUE = 0x35C0FF;
    const C_ORANGE = 0xFF9500;
    const C_GREEN = 0x34C759;
    const C_PURPLE = 0xAF7BFF;
    const C_YELLOW = 0xFFCC00;
    const C_SKY = 0x5AC8FA;
    const C_SILVER = 0xC7C7CC;

    // Unit labels, in the watch language (strings U_*); loaded on first use.
    enum { U_KM, U_MI, U_MIN, U_H, U_M, U_FT, U_MS, U_MPH, U_D, U_K, U_HPA }
    var sUnits = null;

    function unit(index) {
        if (sUnits == null) {
            sUnits = [WatchUi.loadResource(Rez.Strings.U_km), WatchUi.loadResource(Rez.Strings.U_mi),
                      WatchUi.loadResource(Rez.Strings.U_min), WatchUi.loadResource(Rez.Strings.U_h),
                      WatchUi.loadResource(Rez.Strings.U_m), WatchUi.loadResource(Rez.Strings.U_ft),
                      WatchUi.loadResource(Rez.Strings.U_ms), WatchUi.loadResource(Rez.Strings.U_mph),
                      WatchUi.loadResource(Rez.Strings.U_d), WatchUi.loadResource(Rez.Strings.U_k),
                      WatchUi.loadResource(Rez.Strings.U_hpa)];
        }
        return sUnits[index];
    }

    function fmt(v) {
        return v != null ? v.toString() : "--";
    }

    // A distance given in cm as [text, unit], in the user's units.
    function distance(cm, d) {
        if (!d.metricDistance) {
            return [cm != null ? (cm / 160934.4).format("%.1f") : "--", unit(U_MI)];
        }
        return [cm != null ? (cm / 100000.0).format("%.1f") : "--", unit(U_KM)];
    }

    // A height given in meters as [text, unit], in the user's units.
    function height(m, d) {
        if (!d.metricElevation) {
            return [m != null ? (m * 3.28084).format("%d") : "--", unit(U_FT)];
        }
        return [m != null ? m.format("%d") : "--", unit(U_M)];
    }

    // A temperature given in Celsius as text with a degree sign, in the user's units.
    function degrees(c, d) {
        if (c == null) {
            return "--";
        }
        return Math.round(d.metricTemp ? c : c * 1.8 + 32).format("%d") + "°";
    }

    // Seconds since midnight as a clock time.
    function clock(sec, is24) {
        if (sec == null) {
            return "--:--";
        }
        var h = sec / 3600;
        if (!is24) {
            h = h % 12;
            if (h == 0) {
                h = 12;
            }
        }
        return h.format(is24 ? "%02d" : "%d") + ":" + ((sec % 3600) / 60).format("%02d");
    }

    // [text, unit or null] of a field type, from the data snapshot d
    function value(type, d) {
        switch (type) {
            case HR:
                return [fmt(d.heartRate), null];
            case BODY:
                return [fmt(d.bodyBattery), null];
            case STRESS:
                return [fmt(d.stress), null];
            case STEPS:
                return [fmt(d.steps), null];
            case DIST:
                return distance(d.distance, d);
            case KCAL:
                return [fmt(d.calories), null];
            case FLOORS:
                return [fmt(d.floors), null];
            case MINS:
                return [fmt(d.minutes), unit(U_MIN)];
            case RECOVERY:
                return [fmt(d.recovery), unit(U_H)];
            case ALT:
                return height(d.altitude, d);
            case WIND:
                if (!d.metricPace) {
                    return [d.wind != null ? (d.wind * 2.23694).format("%d") : "--", unit(U_MPH)];
                }
                return [d.wind != null ? d.wind.format("%d") : "--", unit(U_MS)];
            case RAIN:
                return [fmt(d.precip), "%"];
            case NOTIF:
                return [d.notifications.toString(), null];
            case RESP:
                return [fmt(d.respiration), null];
            case SPO2:
                return [fmt(d.spo2), "%"];
            case VO2_RUN:
                return [fmt(d.vo2run), null];
            case VO2_BIKE:
                return [fmt(d.vo2bike), null];
            case WEEK_RUN:
                return distance(d.weekRun != null ? d.weekRun * 100 : null, d);
            case WEEK_BIKE:
                return distance(d.weekBike != null ? d.weekBike * 100 : null, d);
            case PRESSURE:
                return [fmt(d.pressure), unit(U_HPA)];
            case SENSOR_TEMP:
                return [degrees(d.sensorTemp, d), null];
            case FEELS:
                return [degrees(d.feelsLike, d), null];
            case HUMIDITY:
                return [fmt(d.humidity), "%"];
            case UV:
                return [d.uv != null ? Math.round(d.uv).format("%d") : "--", null];
            case HILO:
                return [degrees(d.high, d) + "/" + degrees(d.low, d), null];
            case SUN:
                return [clock(d.sunNext(), d.is24), null];
            case MOON:
                return [(50 - 50 * Math.cos(2 * Math.PI * d.moonPhase())).format("%d"), "%"];
            case ZONE2:
                return [clock((d.daySeconds() - d.utcShift + d.zone2 * 3600 + 172800) % 86400, d.is24), null];
            case ALARMS:
                return [d.alarms.toString(), null];
            case CLIMBED:
                return height(d.climbed, d);
            case WEEK:
                return [d.week().toString(), null];
            case EMPTY:
                return ["", null];
        }
        return [d.battery.format("%d"), "%"];
    }

    function icon(type, d) {
        if (type == SUN) {
            return d.sunNext() == d.sunset ? Icons.SUNSET : Icons.SUNRISE;
        }
        return [Icons.HEART, Icons.BOLT, Icons.GAUGE, Icons.STEPS, Icons.PIN, Icons.FLAME, Icons.STAIRS,
                Icons.TIMER, Icons.HOURGLASS, Icons.MOUNTAIN, Icons.WIND, Icons.DROP, Icons.BUBBLE, Icons.BATTERY,
                Icons.LUNGS, Icons.DROP, Icons.SHOE, Icons.BIKE, Icons.SHOE, Icons.BIKE, Icons.BARO, Icons.THERMO,
                Icons.THERMO, Icons.DROPS, Icons.W_SUN, Icons.HILO, Icons.SUNRISE, Icons.MOONPHASE, Icons.GLOBE,
                Icons.ALARM, Icons.CLIMB, Icons.CALENDAR, Icons.HEART][type];
    }

    function color(type) {
        return [C_RED, C_BLUE, C_ORANGE, C_GREEN, C_PURPLE, C_YELLOW, C_SKY,
                C_ORANGE, C_GREEN, C_SILVER, C_SILVER, C_BLUE, C_BLUE, C_GREEN,
                C_SKY, C_RED, C_GREEN, C_SKY, C_PURPLE, C_PURPLE, C_PURPLE, C_SILVER,
                C_ORANGE, C_BLUE, C_YELLOW, C_ORANGE, C_YELLOW, C_SILVER, C_SKY,
                C_SILVER, C_GREEN, C_SILVER, C_SILVER][type];
    }

    // The colour that says how good or bad the value of a field is; null = no such reading.
    function state(type, d) {
        switch (type) {
            case HR:
                return d.heartRate != null ? tone(HR, d.heartRate, d.hrZones) : null;
            case BODY:
                return d.bodyBattery != null ? tone(BODY, d.bodyBattery, null) : null;
            case STRESS:
                return d.stress != null ? tone(STRESS, d.stress, null) : null;
            case SPO2:
                return d.spo2 != null ? tone(SPO2, d.spo2, null) : null;
            case BATT:
                return d.battery > 50 ? C_GREEN : (d.battery > 20 ? C_YELLOW : C_RED);
        }
        return null;
    }

    // The colour of a level of heart rate, Body Battery, stress or SpO2 (kind = that field type);
    // zones = the heart rate zones [zone 1 from, zone 1 to, zone 2 to, zone 3 to, zone 4 to, ...].
    function tone(kind, v, zones) {
        switch (kind) {
            case HR:
                if (zones == null || zones.size() < 5) {
                    return null;
                }
                if (v < zones[0]) {
                    return 0x6B8299;   // at rest
                }
                return band(v, [zones[1], zones[2], zones[3], zones[4]], [0xA0A0A0, C_BLUE, C_GREEN, C_ORANGE, C_RED]);
            case STRESS:
                return band(v, [25, 50, 75], [C_BLUE, C_YELLOW, C_ORANGE, C_RED]);
            case BODY:
                return band(v, [25, 50, 75], [C_RED, C_ORANGE, C_GREEN, C_BLUE]);
            case SPO2:
                return band(v, [79, 89, 94], [C_RED, C_ORANGE, C_YELLOW, C_GREEN]);
        }
        return null;
    }

    // The colour at 40% brightness: the fill under a chart line, the dimmed minutes.
    function dim(c) {
        return ((((c >> 16) & 0xFF) * 2 / 5) << 16) | ((((c >> 8) & 0xFF) * 2 / 5) << 8) | ((c & 0xFF) * 2 / 5);
    }

    // colors[i] for the first limit v does not exceed, else the last colour
    function band(v, limits, colors) {
        for (var i = 0; i < limits.size(); i++) {
            if (v <= limits[i]) {
                return colors[i];
            }
        }
        return colors[limits.size()];
    }

    // The widget a press-and-hold on the field opens (INVALID where the watch has none).
    function complication(type) {
        if (!(Toybox has :Complications)) {
            return null;     // nothing to open: DobaView.layout makes no press targets either
        }
        var none = Complications.COMPLICATION_TYPE_INVALID;
        var weather = Complications.COMPLICATION_TYPE_CURRENT_WEATHER;
        return [Complications.COMPLICATION_TYPE_HEART_RATE, Complications.COMPLICATION_TYPE_BODY_BATTERY,
                Complications.COMPLICATION_TYPE_STRESS, Complications.COMPLICATION_TYPE_STEPS,
                Complications.COMPLICATION_TYPE_STEPS, Complications.COMPLICATION_TYPE_CALORIES,
                Complications.COMPLICATION_TYPE_FLOORS_CLIMBED, Complications.COMPLICATION_TYPE_INTENSITY_MINUTES,
                Complications.COMPLICATION_TYPE_RECOVERY_TIME, Complications.COMPLICATION_TYPE_ALTITUDE,
                weather, weather,
                Complications.COMPLICATION_TYPE_NOTIFICATION_COUNT, Complications.COMPLICATION_TYPE_BATTERY,
                Complications.COMPLICATION_TYPE_RESPIRATION_RATE, Complications.COMPLICATION_TYPE_PULSE_OX,
                Complications.COMPLICATION_TYPE_VO2MAX_RUN, Complications.COMPLICATION_TYPE_VO2MAX_BIKE,
                Complications.COMPLICATION_TYPE_WEEKLY_RUN_DISTANCE, Complications.COMPLICATION_TYPE_WEEKLY_BIKE_DISTANCE,
                Complications.COMPLICATION_TYPE_SEA_LEVEL_PRESSURE, Complications.COMPLICATION_TYPE_CURRENT_TEMPERATURE,
                weather, weather, weather, Complications.COMPLICATION_TYPE_HIGH_LOW_TEMPERATURE,
                Complications.COMPLICATION_TYPE_SUNRISE, none, none, none,
                Complications.COMPLICATION_TYPE_FLOORS_CLIMBED, Complications.COMPLICATION_TYPE_CALENDAR_EVENTS,
                none][type];
    }
}
