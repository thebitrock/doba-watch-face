import Toybox.ActivityMonitor;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.SensorHistory;
import Toybox.Time;
import Toybox.Weather;

// One history chart: reads a metric from the watch into at most BARS values and plots them
// as bars, a line or a filled line. The view keeps one Chart per favourite and decides where
// the plot, its icon and its labels go.
class Chart {

    // The metrics, in the order of the "charts" list in tools/options.json.
    enum { HR, BODY, STRESS, STEPS, ALT, PRESSURE, TEMP, SPO2, FLOORS, KCAL, DIST, MINS, FORECAST, NONE }

    const BARS = 32;           // values across a sensor chart
    const DAYS = 7;            // values of a per-day chart: six days back, then today
    const HOURS = 12;          // values of the weather forecast

    var type = NONE;
    var stamp = -1;            // period() of the minute the chart was loaded in; -1 = never
    var span = 14400;          // seconds of history asked of a sensor chart
    var vals = null;           // the values in display units, null where there is no sample
    var heights = null;        // the same as 0..1 of the plot height; null = nothing to draw
    var tones = null;          // colour of each value when coloured by zone; null entry = own colour
    var rain = null;           // forecast only: chance of rain per hour, 0..1
    var hi = "";               // labels of the largest, smallest and latest value
    var lo = "";
    var cur = "";
    var mHrZones = null;       // for the zone colours of a heart rate chart

    function initialize() {
    }

    function sensor() {
        return type <= STRESS || (type >= ALT && type <= SPO2);
    }

    // Sensor history is costly to walk, so a long chart is re-read less often:
    // every minute up to 2 h, every 12 minutes at 24 h. Everything else every minute.
    function period(minute) {
        return sensor() && span > 7200 ? minute / (span / 7200) : minute;
    }

    function stale(minute) {
        return stamp != period(minute);
    }

    function icon() {
        return [Icons.HEART, Icons.BOLT, Icons.GAUGE, Icons.STEPS, Icons.MOUNTAIN, Icons.BARO, Icons.THERMO,
                Icons.DROP, Icons.STAIRS, Icons.FLAME, Icons.PIN, Icons.TIMER, Icons.W_PARTLY, Icons.HEART][type];
    }

    function color() {
        return [Fields.C_RED, Fields.C_BLUE, Fields.C_ORANGE, Fields.C_GREEN, Fields.C_SILVER, Fields.C_PURPLE,
                Fields.C_ORANGE, Fields.C_RED, Fields.C_SKY, Fields.C_YELLOW, Fields.C_PURPLE, Fields.C_ORANGE,
                Fields.C_YELLOW, Fields.C_RED][type];
    }

    // Reads the metric. zones = also work out a colour per value. d = the data snapshot (units).
    // Returns true when sensor history was walked: the view spreads those over frames.
    function load(metric, seconds, zones, d, minute) {
        type = metric;
        span = seconds;
        stamp = period(minute);
        vals = null;
        rain = null;
        var aux = null;        // goals of the days, or the chance of rain of the hours
        var walked = false;
        var demo = Demo.chart(type);
        if (demo != null) {
            vals = demo[0];
            aux = demo[1];
        } else if (type == FORECAST) {
            aux = loadForecast(d);
        } else if (sensor()) {
            loadSensor(d);
            walked = true;
        } else {
            aux = loadDaily(d);
        }
        finish(zones, aux, d);
        return walked;
    }

    // Buckets the last `span` seconds of the sensor into BARS values, keeping each bucket's peak.
    // When the watch holds less history than asked, what there is fills the whole width.
    function loadSensor(d) {
        var opts = {:period => new Time.Duration(span), :order => SensorHistory.ORDER_OLDEST_FIRST};
        var iter = null;
        var scale = 1.0;
        var shift = 0.0;
        switch (type) {
            case BODY:
                if (SensorHistory has :getBodyBatteryHistory) {
                    iter = SensorHistory.getBodyBatteryHistory(opts);
                }
                break;
            case STRESS:
                if (SensorHistory has :getStressHistory) {
                    iter = SensorHistory.getStressHistory(opts);
                }
                break;
            case ALT:   // the history of a sensor the watch lacks is not there to ask for
                if (SensorHistory has :getElevationHistory) {
                    iter = SensorHistory.getElevationHistory(opts);
                }
                scale = d.metricElevation ? 1.0 : 3.28084;
                break;
            case PRESSURE:
                if (SensorHistory has :getPressureHistory) {
                    iter = SensorHistory.getPressureHistory(opts);
                }
                scale = 0.01;  // Pa to hPa
                break;
            case TEMP:
                if (SensorHistory has :getTemperatureHistory) {
                    iter = SensorHistory.getTemperatureHistory(opts);
                }
                if (!d.metricTemp) {
                    scale = 1.8;
                    shift = 32.0;
                }
                break;
            case SPO2:
                if (SensorHistory has :getOxygenSaturationHistory) {
                    iter = SensorHistory.getOxygenSaturationHistory(opts);
                }
                break;
            default:
                iter = SensorHistory.getHeartRateHistory(opts);
                break;
        }

        if (iter == null) {
            return;      // vals stays null: an empty chart
        }
        var end = Time.now().value();
        var start = end - span;
        var length = span;
        var first = true;
        var peaks = new Array<Numeric or Null>[BARS];
        for (var s = iter.next(); s != null; s = iter.next()) {
            var v = s.data;
            if (v == null) {
                continue;
            }
            var t = s.when.value();
            if (first) {
                first = false;
                if (t > start) {
                    start = t;
                    length = end - start;
                    if (length < 60) {
                        length = 60;
                    }
                }
            }
            var i = (t - start) * BARS / length;
            if (i < 0) {
                i = 0;
            } else if (i >= BARS) {
                i = BARS - 1;
            }
            v = v * scale + shift;
            var peak = peaks[i];
            if (peak == null || v > peak) {
                peaks[i] = v;
            }
        }
        vals = peaks;
    }

    // One value per day. Returns the goal of each day, for the metrics that have one.
    function loadDaily(d) {
        var hist = ActivityMonitor.getHistory();  // newest first, today not included
        var info = ActivityMonitor.getInfo();
        var v = new Array<Numeric or Null>[DAYS];
        var goals = new Array<Numeric or Null>[DAYS];
        var floors = info has :floorsClimbed;     // not on every watch (FR70, vivoactive 6)
        v[DAYS - 1] = pick(d, info.steps, floors ? info.floorsClimbed : null, info.calories, info.distance,
                           info.activeMinutesDay);
        goals[DAYS - 1] = type == STEPS ? info.stepGoal : (type == FLOORS && floors ? info.floorsClimbedGoal : null);
        for (var i = 0; i < DAYS - 1; i++) {
            var at = DAYS - 2 - i;
            v[at] = 0;
            if (i < hist.size()) {
                var h = hist[i];
                floors = h has :floorsClimbed;
                v[at] = pick(d, h.steps, floors ? h.floorsClimbed : null, h.calories, h.distance, h.activeMinutes);
                goals[at] = type == STEPS ? h.stepGoal : (type == FLOORS && floors ? h.floorsClimbedGoal : null);
            }
        }
        vals = v;
        return goals;
    }

    // The value of this chart's metric among a day's totals; 0 when the watch has none.
    function pick(d, steps, floors, kcal, cm, minutes) {
        var v = steps;
        if (type == FLOORS) {
            v = floors;
        } else if (type == KCAL) {
            v = kcal;
        } else if (type == DIST) {
            v = cm != null ? cm / (d.metricDistance ? 100000.0 : 160934.4) : null;
        } else if (type == MINS) {
            v = minutes != null ? minutes.total : null;
        }
        return v != null ? v : 0;
    }

    // Temperature of the coming hours. Returns their chance of rain, 0..100.
    function loadForecast(d) {
        var hours = (Toybox has :Weather) ? Weather.getHourlyForecast() : null;
        if (hours == null || hours.size() == 0) {
            return null;
        }
        var n = hours.size() < HOURS ? hours.size() : HOURS;
        var v = new Array<Numeric or Null>[n];
        var chance = new Array<Numeric or Null>[n];
        for (var i = 0; i < n; i++) {
            var t = hours[i].temperature;
            if (t != null && !d.metricTemp) {
                t = t * 1.8 + 32;
            }
            v[i] = t;
            chance[i] = hours[i].precipitationChance;
        }
        vals = v;
        return chance;
    }

    // Heights, labels and zone colours from vals.
    function finish(zones, aux, d) {
        heights = null;
        tones = null;
        hi = "";
        lo = "";
        cur = "";
        if (vals == null) {
            return;
        }
        var n = vals.size();
        var min = null;
        var max = null;
        var last = null;
        for (var i = 0; i < n; i++) {
            var v = vals[i];
            if (v != null) {
                last = v;
                if (min == null || v < min) {
                    min = v;
                }
                if (max == null || v > max) {
                    max = v;
                }
            }
        }
        var daily = !sensor() && type != FORECAST;
        if (min == null || max == null || (daily && max == 0)) {
            return;
        }

        // The 0-100 scores on their full scale and the day totals from zero;
        // the rest relative to their own range, which is what shows their shape.
        var base = 0.0;
        var top = max.toFloat();
        if (type == BODY || type == STRESS) {
            top = 100.0;
        } else if (!daily) {
            base = min - (max - min) * 0.3 - 2;
        }
        var hs = new Array<Float>[n];
        var colors = zones ? new Array<Number or Null>[n] : null;
        mHrZones = d.hrZones;
        for (var j = 0; j < n; j++) {
            var p = vals[j];
            if (p == null || (daily && p == 0)) {
                hs[j] = 0.0;
            } else {
                var f = (p - base) / (top - base);
                hs[j] = f < 0.06 ? 0.06 : f;
                if (colors != null) {
                    colors[j] = tone(p, aux != null ? aux[j] : null);
                }
            }
        }
        heights = hs;
        tones = colors;
        hi = label(max);
        lo = label(min);
        cur = label(type == FORECAST && vals[0] != null ? vals[0] : last);   // the forecast starts at now

        if (type == FORECAST && aux != null) {
            var r = new Array<Float>[n];
            for (var k = 0; k < n; k++) {
                r[k] = aux[k] != null ? aux[k] / 100.0 : 0.0;
            }
            rain = r;
        }
    }

    function label(v) {
        if (type == STEPS || type == KCAL) {
            return v >= 1000 ? (v / 1000.0).format("%.0f") + Fields.unit(Fields.U_K) : v.format("%d");
        }
        if (type == DIST) {
            return v.format("%.1f");
        }
        var text = Math.round(v).format("%d");
        return type == TEMP || type == FORECAST ? text + "°" : text;
    }

    // The colour of a value when the chart is coloured by zone; null = the chart's own colour.
    function tone(v, goal) {
        if (type <= STRESS) {
            return Fields.tone(type, v, mHrZones);       // the first three metrics are the first three fields
        }
        if (type == SPO2) {
            return Fields.tone(Fields.SPO2, v, null);
        }
        if (type == STEPS || type == FLOORS) {
            // a day that reached its goal keeps the colour, the others go grey
            return goal != null && goal > 0 && v < goal ? 0x707070 : null;
        }
        return null;
    }

    // The plot in the box (x0, y0, w, h) on a baseline. style: 0 bars, 1 line, 2 filled line.
    // s = screen size, the unit of the line thickness. track = baseline colour. plain = one
    // colour only (night, always-on): no zone colours, and the rain in the chart's colour.
    // The width of a bar in a slot bw px wide: the gap between bars is what is left. At least one
    // pixel: two charts on a 240-280 px screen have slots under 2 px, and no bar showed there.
    function barWidth(bw, n) {
        var thick = bw - (n > 10 ? 1.5 : bw * 0.25);
        return thick < 1 ? 1 : thick;
    }

    // rect = [x0, y0, w, h]; one array, as the watches before API 4 take 9 arguments at most.
    function plot(dc, rect, s, color, track, style, plain) {
        var x0 = rect[0];
        var y0 = rect[1];
        var w = rect[2];
        var h = rect[3];
        var T = Graphics.COLOR_TRANSPARENT;
        dc.setColor(track, T);
        dc.fillRectangle(x0, y0 + h, w, 2);
        if (heights == null) {
            return;
        }
        var zoned = plain ? null : tones;
        var n = heights.size();
        var bw = w / n;
        var thick = barWidth(bw, n);

        if (type == FORECAST) {
            // chance of rain as bars behind the temperature line
            if (rain != null) {
                dc.setColor(Fields.dim(plain ? color : Fields.C_BLUE), T);
                for (var k = 0; k < n; k++) {
                    if (rain[k] > 0) {
                        dc.fillRectangle(x0 + k * bw, y0 + h - h * rain[k], thick, h * rain[k]);
                    }
                }
            }
            style = 1;
        }

        if (style == 0) {
            dc.setColor(color, T);
            for (var i = 0; i < n; i++) {
                var bh = h * heights[i];
                if (bh > 0) {
                    if (zoned != null) {
                        dc.setColor(zoned[i] != null ? zoned[i] : color, T);
                    }
                    dc.fillRectangle(x0 + i * bw, y0 + h - bh, thick, bh);
                }
            }
            return;
        }

        var pen = s * 0.008;
        if (pen < 2) {
            pen = 2;
        }
        dc.setPenWidth(pen);
        // Fills first, lines second: a fill would cover the end of its neighbour's line.
        for (var pass = style == 2 ? 0 : 1; pass < 2; pass++) {
            var px = 0;
            var py = 0;
            var joined = false;    // the previous value exists, so a segment ends here
            for (var j = 0; j < n; j++) {
                if (vals[j] == null) {
                    joined = false;
                    continue;
                }
                var x = x0 + (j + 0.5) * bw;
                var y = y0 + h - h * heights[j];
                var c = zoned != null && zoned[j] != null ? zoned[j] : color;
                if (pass == 0) {
                    if (joined) {
                        dc.setColor(Fields.dim(c), T);
                        dc.fillPolygon([[px, y0 + h], [px, py], [x, y], [x, y0 + h]]);
                    }
                } else {
                    dc.setColor(c, T);
                    if (joined) {
                        dc.drawLine(px, py, x, y);
                    }
                    dc.fillCircle(x, y, pen / 2);   // rounds the joints; all there is of a lone sample
                }
                px = x;
                py = y;
                joined = true;
            }
        }
    }
}

// monkeyc -t builds it in; run with `monkeydo <prg> <device> -t`.
(:test)
function testBarsShowInTheSmallestPairOfCharts(logger) {
    var chart = new Chart();
    // 32 bars in one of two charts on a 240 px screen: 0.23 of the screen wide
    return chart.barWidth(0.23 * 240 / 32, 32) >= 1;
}
