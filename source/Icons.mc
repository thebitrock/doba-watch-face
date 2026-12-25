import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

// Icons drawn from primitives, so they scale with the screen and take any color.
// Every icon fits a box of half-size r centered on (x, y); the background is assumed black.
module Icons {

    enum {
        HEART, BOLT, GAUGE, STEPS, PIN, FLAME, BUBBLE, DROP,
        STAIRS, TIMER, HOURGLASS, MOUNTAIN, WIND, BATTERY,
        PHONE_OFF, MOON, ALARM, SUNRISE, SUNSET,
        W_SUN, W_PARTLY, W_CLOUD, W_RAIN, W_SNOW, W_THUNDER, W_FOG,
        BARO, THERMO, DND, BATTERY_LOW,
        LUNGS, SHOE, BIKE, DROPS, HILO, MOONPHASE, GLOBE, CLIMB, CALENDAR
    }

    var phase = 0.0;           // of the moon for MOONPHASE: 0 new, 0.5 full; set by the view

    // The colours the icons bring themselves. The view replaces them with those of its
    // palette (night, always-on).
    var C_SUN = 0xFFCC00;
    var C_CLOUD = 0xBBBBBB;
    var C_RAIN = 0x35C0FF;
    var C_SNOW = 0xFFFFFF;
    var C_SHELL = 0x888888;    // battery outline

    function draw(dc, id, x, y, r, color) {
        var T = Graphics.COLOR_TRANSPARENT;
        var pen = r * 0.26;
        if (pen < 2) {
            pen = 2;
        }
        dc.setPenWidth(pen);
        dc.setColor(color, T);

        switch (id) {
            case HEART:
                dc.fillCircle(x - r * 0.49, y - r * 0.3, r * 0.52);
                dc.fillCircle(x + r * 0.49, y - r * 0.3, r * 0.52);
                dc.fillPolygon([[x - r * 0.96, y - r * 0.12], [x + r * 0.96, y - r * 0.12], [x, y + r * 0.95]]);
                break;
            case BOLT:
                bolt(dc, x, y, r);
                break;
            case GAUGE:
                dc.drawArc(x, y + r * 0.35, r * 0.85, Graphics.ARC_CLOCKWISE, 180, 0);
                dc.drawLine(x, y + r * 0.35, x + r * 0.45, y - r * 0.3);
                dc.fillCircle(x, y + r * 0.35, r * 0.22);
                break;
            case BARO:
                dc.drawCircle(x, y, r * 0.82);
                dc.drawLine(x, y, x + r * 0.42, y - r * 0.42);
                dc.fillCircle(x, y, r * 0.22);
                dc.fillRectangle(x - r * 0.1, y - r * 0.82, r * 0.2, r * 0.3);
                break;
            case THERMO:
                dc.fillRoundedRectangle(x - r * 0.22, y - r, r * 0.44, r * 1.5, r * 0.22);
                dc.fillCircle(x, y + r * 0.52, r * 0.48);
                dc.setColor(Graphics.COLOR_BLACK, T);
                dc.fillRectangle(x - r * 0.06, y - r * 0.7, r * 0.12, r * 0.7);
                break;
            case STEPS:
                foot(dc, x - r * 0.45, y + r * 0.15, r);
                foot(dc, x + r * 0.45, y - r * 0.25, r);
                break;
            case PIN:
                dc.fillCircle(x, y - r * 0.3, r * 0.62);
                dc.fillPolygon([[x - r * 0.55, y - r * 0.02], [x + r * 0.55, y - r * 0.02], [x, y + r]]);
                dc.setColor(Graphics.COLOR_BLACK, T);
                dc.fillCircle(x, y - r * 0.3, r * 0.26);
                break;
            case FLAME:
                dc.fillCircle(x, y + r * 0.3, r * 0.68);
                dc.fillPolygon([[x - r * 0.66, y + r * 0.2], [x - r * 0.1, y - r], [x + r * 0.2, y - r * 0.35],
                                [x + r * 0.5, y - r * 0.6], [x + r * 0.67, y + r * 0.2]]);
                dc.setColor(Graphics.COLOR_BLACK, T);
                dc.fillCircle(x + r * 0.05, y + r * 0.5, r * 0.28);
                break;
            case BUBBLE:
                dc.fillRoundedRectangle(x - r, y - r * 0.8, r * 2, r * 1.3, r * 0.35);
                dc.fillPolygon([[x - r * 0.5, y + r * 0.4], [x - r * 0.5, y + r], [x + r * 0.1, y + r * 0.4]]);
                break;
            case DROP:
                drop(dc, x, y, r);
                break;
            case DROPS:
                drop(dc, x - r * 0.4, y + r * 0.2, r * 0.7);
                drop(dc, x + r * 0.5, y - r * 0.3, r * 0.55);
                break;
            case LUNGS:
                dc.fillEllipse(x - r * 0.48, y + r * 0.25, r * 0.4, r * 0.7);
                dc.fillEllipse(x + r * 0.48, y + r * 0.25, r * 0.4, r * 0.7);
                dc.fillRectangle(x - r * 0.09, y - r, r * 0.18, r * 0.95);
                break;
            case SHOE:
                dc.fillPolygon([[x - r, y + r * 0.6], [x - r, y - r * 0.55], [x - r * 0.4, y - r * 0.55],
                                [x - r * 0.1, y - r * 0.05], [x + r * 0.75, y + r * 0.1], [x + r, y + r * 0.6]]);
                break;
            case BIKE:
                dc.drawCircle(x - r * 0.58, y + r * 0.38, r * 0.4);
                dc.drawCircle(x + r * 0.58, y + r * 0.38, r * 0.4);
                dc.drawLine(x - r * 0.58, y + r * 0.38, x - r * 0.1, y - r * 0.45);
                dc.drawLine(x - r * 0.1, y - r * 0.45, x + r * 0.58, y + r * 0.38);
                dc.drawLine(x - r * 0.4, y - r * 0.5, x + r * 0.2, y - r * 0.5);
                break;
            case HILO:
                dc.fillPolygon([[x - r * 0.5, y - r * 0.9], [x - r, y - r * 0.1], [x, y - r * 0.1]]);
                dc.fillPolygon([[x + r * 0.5, y + r * 0.9], [x, y + r * 0.1], [x + r, y + r * 0.1]]);
                break;
            case MOONPHASE:
                moon(dc, x, y, r, color);
                break;
            case GLOBE:
                dc.drawCircle(x, y, r * 0.85);
                dc.drawEllipse(x, y, r * 0.38, r * 0.85);
                dc.drawLine(x - r * 0.85, y, x + r * 0.85, y);
                break;
            case CLIMB:
                dc.drawLine(x - r, y + r * 0.7, x - r * 0.25, y - r * 0.05);
                dc.drawLine(x - r * 0.25, y - r * 0.05, x + r * 0.15, y + r * 0.35);
                dc.drawLine(x + r * 0.15, y + r * 0.35, x + r * 0.7, y - r * 0.45);
                dc.fillPolygon([[x + r, y - r * 0.9], [x + r * 0.3, y - r * 0.7], [x + r * 0.85, y - r * 0.15]]);
                break;
            case CALENDAR:
                dc.drawRoundedRectangle(x - r * 0.8, y - r * 0.7, r * 1.6, r * 1.5, r * 0.2);
                dc.fillRectangle(x - r * 0.8, y - r * 0.7, r * 1.6, r * 0.5);
                break;
            case STAIRS:
                // Watches without antialiasing fill the whole pixel row in which a polygon ends: half a pixel
                // less, or the icon is a pixel taller there and too near the end of a thick arc.
                var bottom = y + r - (dc has :setAntiAlias ? 0 : 0.5);
                dc.fillPolygon([[x - r, bottom], [x - r, y + r * 0.5], [x - r * 0.45, y + r * 0.5], [x - r * 0.45, y],
                                [x + r * 0.1, y], [x + r * 0.1, y - r * 0.5], [x + r * 0.65, y - r * 0.5],
                                [x + r * 0.65, y - r], [x + r, y - r], [x + r, bottom]]);
                break;
            case TIMER:
                dc.drawCircle(x, y + r * 0.15, r * 0.72);
                dc.drawLine(x, y + r * 0.15, x, y - r * 0.3);
                dc.drawLine(x, y + r * 0.15, x + r * 0.35, y + r * 0.32);
                dc.fillRectangle(x - r * 0.22, y - r, r * 0.44, r * 0.26);
                break;
            case HOURGLASS:
                dc.fillPolygon([[x - r * 0.62, y - r * 0.85], [x + r * 0.62, y - r * 0.85], [x, y + r * 0.1]]);
                dc.fillPolygon([[x - r * 0.62, y + r * 0.85], [x + r * 0.62, y + r * 0.85], [x, y - r * 0.1]]);
                dc.drawLine(x - r * 0.75, y - r * 0.9, x + r * 0.75, y - r * 0.9);
                dc.drawLine(x - r * 0.75, y + r * 0.9, x + r * 0.75, y + r * 0.9);
                break;
            case MOUNTAIN:
                dc.fillPolygon([[x - r, y + r * 0.8], [x - r * 0.3, y - r * 0.75], [x + r * 0.08, y],
                                [x + r * 0.38, y - r * 0.35], [x + r, y + r * 0.8]]);
                break;
            case WIND:
                dc.drawLine(x - r, y - r * 0.5, x + r * 0.4, y - r * 0.5);
                dc.drawLine(x - r, y, x + r, y);
                dc.drawLine(x - r, y + r * 0.5, x + r * 0.1, y + r * 0.5);
                break;
            case BATTERY:
                battery(dc, x - r * 0.05, y, r, 65, color);
                break;
            case BATTERY_LOW:
                battery(dc, x - r * 0.05, y, r, 12, color);
                break;
            case PHONE_OFF:
                dc.drawRoundedRectangle(x - r * 0.5, y - r * 0.9, r, r * 1.8, r * 0.2);
                dc.drawLine(x - r * 0.9, y + r * 0.9, x + r * 0.9, y - r * 0.9);
                break;
            case DND:
                dc.fillCircle(x, y, r * 0.85);
                dc.setColor(Graphics.COLOR_BLACK, T);
                dc.fillRectangle(x - r * 0.5, y - r * 0.14, r, r * 0.28);
                break;
            case MOON:
                dc.fillCircle(x, y, r * 0.8);
                dc.setColor(Graphics.COLOR_BLACK, T);
                dc.fillCircle(x + r * 0.42, y - r * 0.3, r * 0.7);
                break;
            case ALARM:
                dc.drawCircle(x, y + r * 0.1, r * 0.72);
                dc.drawLine(x, y + r * 0.1, x, y - r * 0.3);
                dc.drawLine(x, y + r * 0.1, x + r * 0.32, y + r * 0.25);
                dc.fillCircle(x - r * 0.65, y - r * 0.7, r * 0.22);
                dc.fillCircle(x + r * 0.65, y - r * 0.7, r * 0.22);
                break;
            case SUNRISE:
            case SUNSET:
                // half sun on a horizon, arrow up or down above it
                dc.setClip((x - r).toNumber(), (y - r * 0.45).toNumber(), (r * 2).toNumber(), (r * 0.7).toNumber());
                dc.fillCircle(x, y + r * 0.25, r * 0.58);
                dc.clearClip();
                dc.drawLine(x - r, y + r * 0.45, x + r, y + r * 0.45);
                if (id == SUNRISE) {
                    dc.fillPolygon([[x, y - r * 1.05], [x - r * 0.34, y - r * 0.58], [x + r * 0.34, y - r * 0.58]]);
                } else {
                    dc.fillPolygon([[x, y - r * 0.58], [x - r * 0.34, y - r * 1.05], [x + r * 0.34, y - r * 1.05]]);
                }
                break;
            case W_SUN:
                sun(dc, x, y, r);
                break;
            case W_PARTLY:
                sun(dc, x + r * 0.35, y - r * 0.35, r * 0.72);
                dc.setColor(C_CLOUD, T);
                cloud(dc, x - r * 0.15, y + r * 0.25, r * 0.8);
                break;
            case W_CLOUD:
                dc.setColor(C_CLOUD, T);
                cloud(dc, x, y, r);
                break;
            case W_RAIN:
                dc.setColor(C_CLOUD, T);
                cloud(dc, x, y - r * 0.3, r * 0.8);
                dc.setColor(C_RAIN, T);
                for (var i = -1; i <= 1; i++) {
                    dc.drawLine(x + i * r * 0.45 + r * 0.1, y + r * 0.4, x + i * r * 0.45 - r * 0.12, y + r * 0.95);
                }
                break;
            case W_SNOW:
                dc.setColor(C_CLOUD, T);
                cloud(dc, x, y - r * 0.3, r * 0.8);
                dc.setColor(C_SNOW, T);
                for (var j = -1; j <= 1; j++) {
                    dc.fillCircle(x + j * r * 0.45, y + r * 0.7, r * 0.15);
                }
                break;
            case W_THUNDER:
                dc.setColor(C_CLOUD, T);
                cloud(dc, x, y - r * 0.3, r * 0.8);
                dc.setColor(C_SUN, T);
                bolt(dc, x, y + r * 0.5, r * 0.55);
                break;
            case W_FOG:
                dc.setColor(C_CLOUD, T);
                dc.drawLine(x - r * 0.9, y - r * 0.5, x + r * 0.6, y - r * 0.5);
                dc.drawLine(x - r * 0.6, y, x + r * 0.9, y);
                dc.drawLine(x - r * 0.9, y + r * 0.5, x + r * 0.6, y + r * 0.5);
                break;
        }
    }

    // Battery outline with a level fill; pct 0..100.
    function battery(dc, x, y, r, pct, color) {
        var w = r * 1.9;
        var h = r * 1.05;
        var left = x - r;
        var top = y - h / 2;
        dc.setPenWidth(2);
        dc.setColor(C_SHELL, Graphics.COLOR_TRANSPARENT);
        dc.drawRoundedRectangle(left, top, w, h, r * 0.2);
        dc.fillRectangle(left + w, y - h * 0.2, r * 0.14, h * 0.4);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        var inner = (w - 6) * pct / 100.0;
        if (inner < 2) {
            inner = 2;
        }
        dc.fillRectangle(left + 3, top + 3, inner, h - 6);
    }

    function drop(dc, x, y, r) {
        dc.fillCircle(x, y + r * 0.3, r * 0.6);
        dc.fillPolygon([[x - r * 0.56, y + r * 0.1], [x + r * 0.56, y + r * 0.1], [x, y - r]]);
    }

    // The moon as it looks at `phase` (northern hemisphere: waxing is lit on the right).
    function moon(dc, x, y, r, color) {
        var T = Graphics.COLOR_TRANSPARENT;
        var size = r * 0.85;
        var k = Math.cos(2 * Math.PI * phase);   // 1 at new moon, -1 at full
        dc.fillCircle(x, y, size);
        // the dark half, then the bulge between the halves: dark before half moon, lit after
        dc.setColor(Graphics.COLOR_BLACK, T);
        dc.setClip((phase < 0.5 ? x - size - 1 : x).toNumber(), (y - size - 1).toNumber(),
                   (size + 2).toNumber(), (2 * size + 2).toNumber());
        dc.fillCircle(x, y, size + 1);
        dc.clearClip();
        var bulge = size * (k < 0 ? -k : k);
        if (bulge >= 1) {
            dc.setColor(k > 0 ? Graphics.COLOR_BLACK : color, T);
            dc.fillEllipse(x, y, bulge, size);
        }
        dc.setColor(color, T);
        dc.setPenWidth(1);
        dc.drawCircle(x, y, size);               // keeps a new moon visible
    }

    function bolt(dc, x, y, r) {
        dc.fillPolygon([[x + r * 0.25, y - r], [x - r * 0.65, y + r * 0.15], [x - r * 0.05, y + r * 0.15],
                        [x - r * 0.25, y + r], [x + r * 0.65, y - r * 0.2], [x + r * 0.05, y - r * 0.2]]);
    }

    function foot(dc, x, y, r) {
        dc.fillEllipse(x, y - r * 0.2, r * 0.34, r * 0.5);
        dc.fillCircle(x, y + r * 0.62, r * 0.22);
    }

    function sun(dc, x, y, r) {
        dc.setColor(C_SUN, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x, y, r * 0.42);
        for (var i = 0; i < 8; i++) {
            var a = i * Math.PI / 4;
            var c = Math.cos(a);
            var s = Math.sin(a);
            dc.drawLine(x + c * r * 0.64, y + s * r * 0.64, x + c * r * 0.98, y + s * r * 0.98);
        }
    }

    function cloud(dc, x, y, r) {
        dc.fillCircle(x - r * 0.42, y + r * 0.12, r * 0.42);
        dc.fillCircle(x + r * 0.08, y - r * 0.15, r * 0.56);
        dc.fillCircle(x + r * 0.56, y + r * 0.17, r * 0.37);
        dc.fillRectangle(x - r * 0.42, y + r * 0.1, r * 0.98, r * 0.44);
    }
}
