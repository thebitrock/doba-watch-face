import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Complications;
import Toybox.Lang;
import Toybox.Math;
import Toybox.SensorHistory;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.UserProfile;
import Toybox.Weather;

// Everything the face shows, read from the watch in one place. The view calls readFast()
// every frame and readSlow() once a minute; drawing code only ever looks at this object,
// which is also where the test build substitutes fixed values (Demo.apply).
class DobaData {

    // Clock and system settings
    var hour = 0;
    var min = 0;
    var sec = 0;
    var epoch = 0;               // now, seconds since 1970 (UTC)
    var utcShift = 0;            // local time minus UTC, seconds
    var zone2 = 0;               // the second time zone, hours from UTC (an option, set by the view)
    var is24 = true;
    var metricDistance = true;
    var metricTemp = true;
    var metricElevation = true;
    var metricPace = true;
    var burnIn = false;          // the screen needs the always-on frame while asleep

    // Device and phone
    var battery = 0.0;           // percent
    var batteryDays = null;
    var charging = false;
    var phoneConnected = true;
    var doNotDisturb = false;
    var alarms = 0;
    var notifications = 0;

    // Activity, live
    var heartRate = null;
    var steps = null;
    var stepGoal = null;
    var distance = null;         // cm
    var calories = null;
    var floors = null;
    var floorGoal = null;
    var minutes = null;          // intensity minutes this week
    var minuteGoal = null;
    var recovery = null;         // hours
    var respiration = null;      // breaths per minute
    var climbed = null;          // meters today
    var moveBar = 0;             // 0 = moved lately, up to 5
    var sleepMode = false;       // the watch says it is in sleep mode

    // Slow sources
    var bodyBattery = null;
    var stress = null;
    var altitude = null;         // meters
    var temp = null;             // Celsius
    var wind = null;             // m/s
    var condition = null;        // Weather.CONDITION_*
    var precip = null;           // percent
    var sunrise = null;          // seconds since local midnight
    var sunset = null;
    var sleepFrom = null;        // the user's usual sleep window, seconds since local midnight
    var sleepTo = null;
    var spo2 = null;             // percent
    var pressure = null;         // hPa
    var sensorTemp = null;       // Celsius, the watch's own sensor
    var feelsLike = null;        // Celsius
    var humidity = null;         // percent
    var uv = null;
    var high = null;             // Celsius, today
    var low = null;
    var vo2run = null;
    var vo2bike = null;
    var weekRun = null;          // meters this week
    var weekBike = null;
    var hrZones = null;          // [zone 1 from, zone 1 to, zone 2 to, zone 3 to, zone 4 to, zone 5 to]

    function initialize() {
    }

    function readFast() {
        var clock = System.getClockTime();
        hour = clock.hour;
        min = clock.min;
        sec = clock.sec;
        utcShift = clock.timeZoneOffset;
        epoch = Time.now().value();

        var settings = System.getDeviceSettings();
        is24 = settings.is24Hour;
        metricDistance = settings.distanceUnits != System.UNIT_STATUTE;
        metricTemp = settings.temperatureUnits != System.UNIT_STATUTE;
        metricElevation = settings.elevationUnits != System.UNIT_STATUTE;
        metricPace = settings.paceUnits != System.UNIT_STATUTE;
        burnIn = (settings has :requiresBurnInProtection) && settings.requiresBurnInProtection;   // not on the D2 Charlie
        phoneConnected = settings.phoneConnected;
        doNotDisturb = settings.doNotDisturb;
        alarms = settings.alarmCount;
        notifications = settings.notificationCount;

        var stats = System.getSystemStats();
        battery = stats.battery;
        batteryDays = (stats has :batteryInDays) ? stats.batteryInDays : null;
        charging = stats.charging;

        var act = ActivityMonitor.getInfo();
        steps = act.steps;
        stepGoal = act.stepGoal;
        distance = act.distance;
        calories = act.calories;
        // Not every watch counts floors or recovery time (FR70, vivoactive 6, Venu 3): reading a
        // field the watch lacks stops the face, so each of those is asked for first.
        floors = (act has :floorsClimbed) ? act.floorsClimbed : null;
        floorGoal = (act has :floorsClimbedGoal) ? act.floorsClimbedGoal : null;
        minutes = act.activeMinutesWeek != null ? act.activeMinutesWeek.total : null;
        minuteGoal = act.activeMinutesWeekGoal;
        recovery = (act has :timeToRecovery) ? act.timeToRecovery : null;
        respiration = (act has :respirationRate) ? act.respirationRate : null;
        climbed = (act has :metersClimbed) ? act.metersClimbed : null;
        moveBar = act.moveBarLevel != null ? act.moveBarLevel : 0;
        sleepMode = (act has :isSleepMode) && act.isSleepMode == true;
        heartRate = readHeartRate();
    }

    function readSlow() {
        // Body Battery pauses off the wrist: fall back to the last known value of the past 4 h.
        bodyBattery = (SensorHistory has :getBodyBatteryHistory)
            ? latest(SensorHistory.getBodyBatteryHistory({:period => new Time.Duration(14400)})) : null;
        stress = (SensorHistory has :getStressHistory) ? latest(SensorHistory.getStressHistory({:period => 5})) : null;
        // ... and not every watch has a barometer (vivoactive 6)
        altitude = (SensorHistory has :getElevationHistory) ? latest(SensorHistory.getElevationHistory({:period => 3})) : null;
        spo2 = (SensorHistory has :getOxygenSaturationHistory) ? latest(SensorHistory.getOxygenSaturationHistory({:period => 1})) : null;
        sensorTemp = (SensorHistory has :getTemperatureHistory) ? latest(SensorHistory.getTemperatureHistory({:period => 1})) : null;
        var pa = (SensorHistory has :getPressureHistory) ? latest(SensorHistory.getPressureHistory({:period => 1})) : null;
        pressure = pa != null ? pa / 100 : null;

        temp = null;
        wind = null;
        condition = null;
        precip = null;
        feelsLike = null;
        humidity = null;
        uv = null;
        high = null;
        low = null;
        var weather = (Toybox has :Weather) ? Weather.getCurrentConditions() : null;   // not on the Approach S62
        if (weather != null) {
            temp = weather.temperature;
            wind = weather.windSpeed;
            condition = weather.condition;
            precip = weather.precipitationChance;
            feelsLike = weather.feelsLikeTemperature;
            humidity = weather.relativeHumidity;
            uv = (weather has :uvIndex) ? weather.uvIndex : null;
            high = weather.highTemperature;
            low = weather.lowTemperature;
        }
        // Sun times come from the system complications: no location permission needed.
        // Watches before API 4.2 have no complications: no sun times there.
        var complications = Toybox has :Complications;
        sunrise = complications ? complicationValue(Complications.COMPLICATION_TYPE_SUNRISE) : null;
        sunset = complications ? complicationValue(Complications.COMPLICATION_TYPE_SUNSET) : null;
        if (!complications && weather != null && (Weather has :getSunrise)) {
            var where = weather.observationLocationPosition;     // where the forecast is for
            if (where != null) {
                var now = Time.now();
                sunrise = sinceMidnight(Weather.getSunrise(where, now));
                sunset = sinceMidnight(Weather.getSunset(where, now));
            }
        }

        var profile = UserProfile.getProfile();
        sleepFrom = profile.sleepTime != null ? profile.sleepTime.value() : null;
        sleepTo = profile.wakeTime != null ? profile.wakeTime.value() : null;
        vo2run = (profile has :vo2maxRunning) ? profile.vo2maxRunning : null;
        vo2bike = (profile has :vo2maxCycling) ? profile.vo2maxCycling : null;
        hrZones = UserProfile.getHeartRateZones(UserProfile.HR_ZONE_SPORT_GENERIC);
        weekRun = complications ? complicationValue(Complications.COMPLICATION_TYPE_WEEKLY_RUN_DISTANCE) : null;
        weekBike = complications ? complicationValue(Complications.COMPLICATION_TYPE_WEEKLY_BIKE_DISTANCE) : null;
    }

    function readHeartRate() {
        var info = Activity.getActivityInfo();
        if (info != null && info.currentHeartRate != null) {
            return info.currentHeartRate;
        }
        var sample = ActivityMonitor.getHeartRateHistory(1, true).next();
        if (sample != null && sample.heartRate != ActivityMonitor.INVALID_HR_SAMPLE) {
            return sample.heartRate;
        }
        return null;
    }

    // A moment as seconds since local midnight, the way the sun complications give it.
    function sinceMidnight(moment) {
        return moment != null ? (moment.value() - Time.today().value() + 86400) % 86400 : null;
    }

    // Current value of a native complication (sunrise/sunset: seconds since local midnight).
    function complicationValue(type) {
        try {
            var c = Complications.getComplication(new Complications.Id(type));
            return c.value;
        } catch (e) {
            return null;
        }
    }

    // Newest non-empty sample of a SensorHistory iterator.
    function latest(iter) {
        if (iter == null) {
            return null;    // the history exists but the watch keeps none (SpO2 on the fenix 5 Plus)
        }
        for (var s = iter.next(); s != null; s = iter.next()) {
            if (s.data != null) {
                return s.data.toNumber();
            }
        }
        return null;
    }

    // Seconds since local midnight.
    function daySeconds() {
        return hour * 3600 + min * 60 + sec;
    }

    // The next of sunrise and sunset, seconds since midnight (tomorrow's sunrise as today's).
    function sunNext() {
        var now = daySeconds();
        return sunrise != null && sunset != null && now >= sunrise && now < sunset ? sunset : sunrise;
    }

    // Where the moon is in its cycle: 0 new, 0.5 full, towards 1 new again.
    function moonPhase() {
        // new moons are 29.530588 days apart; one was on 2000-01-06 18:14 UTC
        return ((epoch - 947182440) % 2551443) / 2551443.0;
    }

    // ISO week number of today.
    function week() {
        var g = Gregorian.info(new Time.Moment(epoch), Time.FORMAT_SHORT);
        var leap = g.year % 4 == 0 && (g.year % 100 != 0 || g.year % 400 == 0);
        var doy = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334][g.month - 1] + g.day
                  + (leap && g.month > 2 ? 1 : 0);
        var weekday = g.day_of_week == 1 ? 7 : g.day_of_week - 1;        // Monday = 1
        var jan1 = ((weekday - doy) % 7 + 7) % 7 + 1;                    // weekday of January 1st
        var n = (doy - weekday + 10) / 7;
        if (n < 1) {
            // the last week of last year: 53 when that year began on a Thursday (or a Wednesday, if leap)
            var before = g.year - 1;
            var leapBefore = before % 4 == 0 && (before % 100 != 0 || before % 400 == 0);
            return jan1 == 5 || (jan1 == 6 && leapBefore) ? 53 : 52;
        }
        if (n == 53 && !(jan1 == 4 || (jan1 == 3 && leap))) {
            return 1;
        }
        return n;
    }

    // Between sunset and sunrise; false while the sun times are unknown.
    function dark() {
        var now = daySeconds();
        return sunrise != null && sunset != null && (now < sunrise || now > sunset);
    }

    // The watch is in sleep mode, or it is inside the user's usual sleep window.
    function asleep() {
        if (sleepMode) {
            return true;
        }
        if (sleepFrom == null || sleepTo == null) {
            return false;
        }
        var now = daySeconds();
        return sleepFrom <= sleepTo ? (now >= sleepFrom && now < sleepTo) : (now >= sleepFrom || now < sleepTo);
    }
}
