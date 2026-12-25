import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Application;
import Toybox.Complications;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.SensorHistory;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;
import Toybox.Weather;

// Data-dense, configurable watch face for AMOLED and MIP Garmin watches, 218 to 466 px
// (manifest.xml). Everything is laid out in shares of the screen width.
//
//          ── top arc (daylight / battery / body battery) ──
//                  sunrise  sunset
//          DATE   weather  temp  rain%
//         (status)  22:48  ss
//           slot 1     slot 2     slot 3
//           slot 4     slot 5     slot 6
//               [ history chart ]
//             battery  days  notifications
//          ── bottom arc (steps / floors / minutes / battery) ──
//
// The other layouts trade rows for space: bigger fields, a bigger time, two charts side by
// side, or one tall chart (see layout()).
//
// What goes where is chosen on the phone or in the on-watch menu (tools/options.json).
// Press and hold a field to open its widget; press and hold a chart for the next favourite.
//
// Layout rule: nothing touches the arcs or a neighbour. Every row is checked against
// safeHalf() and falls back (smaller size, or dropping its least important part) to fit.
class DobaView extends WatchUi.WatchFace {

    // Calibration knobs shared by all layouts: fractions of the screen size.
    // The per-layout positions are in layout().
    const X_COL = 0.283;       // side columns of the data rows, offset from center
    const Y_SUN = 0.135;       // sunrise / sunset row
    const CLEAR = 0.024;       // least distance kept from the arcs
    const SIZE_LARGE = 0.094;  // font heights
    const SIZE_VALUE = 0.08;
    const SIZE_COMPACT = 0.068;
    const SIZE_TEXT = 0.062;
    const SIZE_TINY = 0.052;
    const ARC_PEN = 0.02;      // edge arc thickness
    const CHART_H = 0.09;
    const CHART_W = 0.40;
    const R_CURVE = 0.413;     // rows bent along the arcs: radius of the middle of their text
    const CURVE_MAX = 27;      // ... and how far from the top or bottom they may reach, degrees
    const CHART_PAIR_W = 0.26; // each of two charts side by side,
    const CHART_PAIR_X = 0.16; // centered this far from the middle

    const LEFT = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;
    const CENTER = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
    const T = Graphics.COLOR_TRANSPARENT;

    // The colours of the frame being drawn. palette() sets them: as below by day, all in
    // shades of red in night mode, dimmed while the screen is in always-on.
    var WHITE = 0xFFFFFF;
    var C_TEXT = 0xBBBBBB;     // secondary text
    var C_DIM = 0x808080;      // units, chart labels
    var C_TRACK = 0x4A4A4A;
    var C_SUN = 0xFFB300;
    var C_RED = 0xFF3B30;
    var C_BLUE = 0x35C0FF;
    var C_ORANGE = 0xFF9500;
    var C_GREEN = 0x34C759;
    var C_PURPLE = 0xAF7BFF;
    var C_YELLOW = 0xFFCC00;
    var C_SKY = 0x5AC8FA;
    var C_AOD_DIM = 0xD2D2D2;  // date and icons of the plain always-on frames
    var mTint = 0xFFFFFF;      // time, and everything else in the theme colour
    var mRed = false;          // the palette is the night one
    var mGain = 255;           // brightness of the palette, 255 = full

    const ZONE_CHART = -1;

    // Options (see loadConfig)
    var mThemeColor = 0xFFFFFF;
    var mMono = false;         // icons, arcs and chart in the theme color
    var mTimeChoice = 0;       // the typeface picked in the settings
    var mTimeFace = "BionicBold";   // ... and the one drawn: the watch may lack the one picked
    var mTimeScale = 1.0;      // of the layout's time size
    var mMaxStatus = 4;        // status icons that fit between the date and the first row of fields
    var mTimeGrow = 1.0;       // what the typeface needs to look as large as the others
    var mTimeDy = 0.0;         // and to sit at the same height, in font heights
    var mTimeHalf = 0.255;     // half the height of its digits, in font heights
    var mMinuteColor = 0;      // minutes: 0 as the hours, 1 white, 2 grey, 3 the theme colour dimmed
    var mLeadingZero = true;   // 09:05 rather than 9:05 on a 24 h clock
    var mDateFormat = 0;       // 0 SUN 6 DEC, 1 06.12, 2 SUN 06.12, 3 SUN 6 DEC W49
    var mTopRow = 0;           // 0 sunrise and sunset, 1 next sun event and day length, 2 second time zone,
                               // 3 moon phase, 4 nothing
    var mWeatherExtra = 0;     // beside the temperature: 0 chance of rain, 1 feels like, 2 high and low,
                               // 3 wind, 4 nothing
    var mArcPen = ARC_PEN;     // thickness of the edge arcs, as a fraction of the screen
    var mArcSegments = false;  // arcs cut into segments
    var mCurved = false;       // the top row and the device row follow their arcs
    var mPreset = 0;           // 0 full, 1 large fields, 2 minimal, 3 two charts, 4 big chart, 5 three rows, 6 three rows + chart,
                               // 7 two rows + two charts, 8 three rows + two charts
    var mSeconds = true;
    var mAod = 0;              // always-on shows: 0 time and date, 1 also the first row of fields,
                               // 2 time only, 3 the whole face dimmed, 4 nothing
    var mAodGain = 136;        // palette brightness of the always-on frame
    var mStatus = [true, true, true, true, true, false, true];  // status icons, as in the settings group
    var mHoldFields = true;    // press-and-hold on a field opens its widget
    var mHoldChart = true;     // press-and-hold on a chart moves to the next favourite
    var mSaver = 0;            // battery saver: 0 off, 1 below 15 %, 2 below 30 %
    var mSaving = false;       // ... and it is on right now: no seconds, no chart rotation
    var mNight = 0;            // night mode: 0 off, 1 sunset to sunrise, 2 sleep time, 3 with Do Not Disturb
    var mTopArc = 0;           // 0 daylight, the rest see drawArcs
    var mBottomArc = 0;        // an M_* value
    var mFav = [];             // chart metrics to go through: the favourites that are not "None"
    var mChartPos = 0;         // the favourite shown first; press-and-hold moves it on
    var mSpan = 14400;         // seconds of history in the sensor charts
    var mChartStyle = 0;       // 0 bars, 1 line, 2 filled line
    var mChartColor = 0;       // 0 the metric's colour, 1 by zone, 2 the theme colour
    var mChartLabels = 0;      // 0 min and max, 1 current value, 2 none
    var mRotate = 0;           // seconds between automatic chart changes, 0 = off
    var mSlots = [0, 1, 2, 4, 3, 5, 6, 7, 9];
    var mFieldSize = 0;        // data fields: 0 the layout's own size, 1 a step smaller, 2 the largest
    var mShowUnits = true;
    var mStateColor = false;   // values take the colour of their state (heart rate zone, stress level, ...)

    // Layout (see layout)
    var mDirty = true;
    var mS = 416;              // screen size
    var mCx = 208;
    var mShowSun = true;
    var mChartCount = 1;       // charts this layout shows side by side: 0, 1 or 2
    var mChartH = CHART_H;
    var mPairW = CHART_PAIR_W; // width of each of two charts side by side,
    var mPairX = CHART_PAIR_X; // ... centered this far from the middle
    var mYSun = Y_SUN;         // top row
    var mYDate = 0.225;
    var mYTime = 0.415;
    var mYChart = 0.74;        // chart top edge
    var mYDevice = 0.885;
    var mRowY = [0.60, 0.69];
    var mY0 = 0;               // top of the round face on a screen taller than it is wide, px
    var mOy = 0;               // mY0, plus the burn-in nudge while always-on draws the rows
    var mTier = 1;             // size tier the data rows start from (see rowTier)
    var mTimeH = 100;
    var mFontTime = Graphics.FONT_NUMBER_THAI_HOT;
    var mFontValue = null;                     // large value size, loaded only for the rows that start from it
    var mFontValueS = Graphics.FONT_SMALL;     // standard value size
    var mFontValueC = Graphics.FONT_TINY;      // compact value size, the last resort of a tight row
    var mFontText = Graphics.FONT_XTINY;
    var mFontTiny = Graphics.FONT_XTINY;
    var mFontArc = null;       // scalable font of the rows bent along the arcs, when the watch has one
    var mBitmap = false;       // the data is drawn with bitmap fonts (see Fonts.mc)
    var mZones = [];
    var mSleeping = false;
    var mLowPower = false;     // asleep this frame: redrawn once a minute

    // What the face shows: read every frame, the slow part once a minute.
    var mD = new DobaData();
    var mCharts = [new Chart(), new Chart(), new Chart()];  // one per favourite, so going back costs nothing
    var mLastMin = -1;

    function initialize() {
        WatchFace.initialize();
        loadConfig();
    }

    // Also runs when the settings menu closes, so its picks apply at once.
    function onShow() as Void {
        loadConfig();
    }

    // Let go of the last layout's fonts before loading others: on watches before API 4 they are in the
    // app's memory, and holding both sets ran an Enduro (112 KB) out of it. Changed settings let go
    // of them at once, so the data of the next frame is read with room to spare (FR945, 96 KB).
    function releaseFonts() {
        mFontValue = null;
        mFontValueS = null;
        mFontValueC = null;
        mFontText = null;
        mFontTiny = null;
        mFontTime = null;
    }

    // New settings from the phone. The old charts' history goes at once, so it is not held while the
    // new layout loads (FR945, 96 KB); on a mere return to the face it stays on screen until re-read.
    function onNewSettings() {
        for (var c = 0; c < 3; c++) {
            mCharts[c] = new Chart();
        }
        loadConfig();
    }

    function loadConfig() {
        releaseFonts();   // nothing draws before layout() loads them again
        Config.applyPreset();
        var theme = Config.get(Opt.THEME);
        mThemeColor = theme == 12 ? Config.customColor()
            : [0xFFFFFF, 0x4FD8FF, 0xFFC24A, 0x5DE08A, 0xFF5A4D, 0xFF8A3D, 0xFF6FB5, 0xB18CFF, 0x5B9DFF, 0x7DE8C8,
               0xFFE14A, 0xC9CED6][theme];
        mTimeChoice = Config.get(Opt.TIME_FONT);
        mTimeScale = [1.0, 0.86, 1.1][Config.get(Opt.TIME_SIZE)];
        mMinuteColor = Config.get(Opt.MINUTE_COLOR);
        mLeadingZero = Config.get(Opt.LEADING_ZERO) == 1;
        mDateFormat = Config.get(Opt.DATE_FORMAT);
        mTopRow = Config.get(Opt.TOP_ROW);
        // Where the watch can never tell the sun times (fenix 5, D2 Air...), the moon stands in.
        var sun = (Toybox has :Complications) || ((Toybox has :Weather) && (Weather has :getSunrise));
        if (!sun && mTopRow < 2) {
            mTopRow = 3;
        }
        mWeatherExtra = Config.get(Opt.WEATHER_EXTRA);
        mArcPen = ARC_PEN * [1.0, 0.6, 1.5][Config.get(Opt.ARC_WIDTH)];
        mArcSegments = Config.get(Opt.ARC_STYLE) == 1;
        mCurved = Config.get(Opt.ARC_TEXT) == 1;   // layout() also needs a vector font for it
        mGain = -1;      // palette() works the colours out again
        mMono = Config.get(Opt.ICONS) == 1;
        mPreset = Config.get(Opt.LAYOUT);
        mSeconds = Config.get(Opt.SECONDS) == 1;
        mAod = Config.get(Opt.AOD);
        // The system blanks an always-on frame above ~10 % luminance. These keep the fullest
        // frame under 8 %: the whole face has far more lit pixels than the time alone.
        var low = Config.get(Opt.AOD_LEVEL) == 0;
        mAodGain = mAod == 3 ? (low ? 82 : 115) : (low ? 96 : 136);
        for (var s = 0; s < 7; s++) {
            mStatus[s] = Config.get(Opt.ST_PHONE + s) == 1;
        }
        mHoldFields = Config.get(Opt.HOLD_FIELDS) == 1;
        mHoldChart = Config.get(Opt.HOLD_CHART) == 1;
        mSaver = Config.get(Opt.SAVER);
        mNight = Config.get(Opt.NIGHT);
        mTopArc = Config.get(Opt.TOP_ARC);
        mBottomArc = Config.get(Opt.BOTTOM_ARC);
        // Some watches keep no body battery or stress history at all: their charts are skipped, and
        // their fields show the barometer and the sensor temperature.
        var noBody = !(SensorHistory has :getBodyBatteryHistory);
        var noStress = !(SensorHistory has :getStressHistory);
        mFav = [];
        for (var c = 0; c < 3; c++) {
            var metric = Config.get(Opt.CHART + c);
            if (metric != Chart.NONE && !(noBody && metric == Chart.BODY) && !(noStress && metric == Chart.STRESS)) {
                mFav.add(metric);
            }
            mCharts[c].stamp = -1;   // read again: the metric, period or colouring may have changed
        }
        mChartPos = mFav.size() > 0 ? Config.get(Opt.CHART_POS) % mFav.size() : 0;
        mSpan = [7200, 14400, 28800, 86400][Config.get(Opt.CHART_SPAN)];
        mChartStyle = Config.get(Opt.CHART_STYLE);
        mChartColor = Config.get(Opt.CHART_COLOR);
        mChartLabels = Config.get(Opt.CHART_LABELS);
        mRotate = [0, 10, 30, 60][Config.get(Opt.CHART_ROTATE)];
        for (var i = 0; i < 9; i++) {
            mSlots[i] = Config.get(Opt.SLOT1 + i);
            if (noBody && mSlots[i] == Fields.BODY) {
                mSlots[i] = Fields.PRESSURE;
            } else if (noStress && mSlots[i] == Fields.STRESS) {
                mSlots[i] = Fields.SENSOR_TEMP;
            }
        }
        mFieldSize = Config.get(Opt.FIELD_SIZE);
        mShowUnits = Config.get(Opt.SHOW_UNITS) == 1;
        mStateColor = Config.get(Opt.STATE_COLOR) == 1;
        mD.zone2 = Config.get(Opt.TZ_OFFSET) - 12;
        mDirty = true;   // re-run layout()
        mLastMin = -1;   // re-read the slow sources
    }

    function onLayout(dc as Dc) as Void {
        layout(dc);
    }

    // Positions, fonts and press targets for the chosen layout.
    function layout(dc) {
        mDirty = false;
        mS = dc.getWidth();
        mCx = mS / 2;
        // A rectangular screen (Venu Sq 2, Venu X1) shows the round face in its middle.
        mY0 = (dc.getHeight() - mS) / 2;
        mOy = mY0;

        // Full: sun row, two rows of fields, chart.
        mShowSun = mTopRow != 4;
        mChartCount = 1;
        mChartH = CHART_H;
        mPairW = CHART_PAIR_W;
        mPairX = CHART_PAIR_X;
        mYDate = 0.225;
        mYTime = 0.415;
        mRowY = [0.60, 0.69];
        mYChart = 0.74;
        mYDevice = 0.885;
        mTier = 1;
        var timeSize = 0.39;
        if (mPreset == 1) {
            // Large fields: no chart, bigger rows.
            mChartCount = 0;
            mRowY = [0.595, 0.70];
            mYDevice = 0.815;
            mTier = 0;
        } else if (mPreset == 2) {
            // Minimal: date, bigger time, one row.
            mShowSun = false;
            mChartCount = 0;
            mYDate = 0.215;
            mYTime = 0.43;
            mRowY = [0.655];
            mYDevice = 0.80;
            mTier = 0;
            timeSize = 0.43;
        } else if (mPreset == 3) {
            // Two charts: one row, then two charts side by side, each under its own heading.
            mRowY = [0.60];
            mChartCount = 2;
            mYChart = 0.705;
            mChartH = 0.10;
        } else if (mPreset == 4) {
            // Big chart: one row, then one tall chart.
            mRowY = [0.60];
            mYChart = 0.675;
            mChartH = 0.15;
        } else if (mPreset == 5) {
            // Three rows: nine fields, no chart, a slightly smaller time. The last row stays
            // above the height at which the bottom arc begins.
            mChartCount = 0;
            mYTime = 0.405;
            timeSize = 0.36;
            mRowY = [0.59, 0.675, 0.76];
        } else if (mPreset == 6) {
            // Three rows and a chart: nine fields above a low chart, under a smaller time.
            mYTime = 0.385;
            timeSize = 0.33;
            mRowY = [0.53, 0.608, 0.686];
            mYChart = 0.732;
            mChartH = 0.078;
        } else if (mPreset == 7) {
            // Two rows and two charts: six fields, then two charts side by side.
            mYTime = 0.385;
            timeSize = 0.33;
            mRowY = [0.53, 0.612];
            mChartCount = 2;
            mYChart = 0.72;
            mChartH = 0.083;
        } else if (mPreset == 8) {
            // Three rows and two charts: nine fields, then two low charts side by side under their
            // headings, under the smallest time. The charts stay above the device row and, at their
            // outer corners, the same distance from the bottom arc as everything else.
            mYTime = 0.365;
            timeSize = 0.31;
            mRowY = [0.50, 0.574, 0.648];
            mChartCount = 2;
            mYChart = 0.758;
            mChartH = 0.062;
            mPairW = 0.23;     // so low, their outer corners come near the arc: narrower and closer
            mPairX = 0.152;    // together, they keep 18 px from it even with thick arcs
        }

        // The size picked for the fields: a step down from the layout's own, or the largest. Not the
        // largest in three rows and two charts, where under 6 px (at 416) would stay between the rows,
        // and not beside charts on a watch with 96 or 112 KB: with 24 hours of history a third font
        // stopped the face (FR945, Enduro).
        if (mFieldSize == 1) {
            mTier++;
        } else if (mFieldSize == 2 && mPreset != 8
                && (mChartCount == 0 || System.getSystemStats().totalMemory > 120000)) {
            mTier = 0;
            if (mPreset == 5) {
                mRowY = [0.57, 0.65, 0.73];   // higher, where the last row is wide enough for them
            }
        }

        // A column of four status icons is 0.235 of the screen tall: where the first row of
        // fields comes closer to the time than that allows, three are shown.
        mMaxStatus = mYTime + 0.118 <= mRowY[0] - tierIcon(mTier) / mS - 0.012 ? 4 : 3;

        // Thicker arcs take room from the rows next to them: those move in by as much.
        if (mArcPen > ARC_PEN) {
            mYDevice -= (mArcPen - ARC_PEN) * 1.4;
            mYSun = Y_SUN + mArcPen - ARC_PEN;
        } else {
            mYSun = Y_SUN;
        }

        releaseFonts();
        // A watch without Roboto Condensed as a scalable font gets the bitmap ones (see Fonts.mc).
        var bitmap = !hasFace(1);
        mBitmap = bitmap;
        mFontValueS = dataFont(bitmap, "RobotoCondensedBold", mS * SIZE_VALUE, BitmapFonts.value(), Graphics.FONT_SMALL);
        mFontValueC = dataFont(bitmap, "RobotoCondensedBold", mS * SIZE_COMPACT, BitmapFonts.compact(), Graphics.FONT_TINY);
        if (mTier == 0) {
            mFontValue = dataFont(bitmap, "RobotoCondensedBold", mS * SIZE_LARGE, BitmapFonts.large(), Graphics.FONT_SMALL);
        }
        mFontText = dataFont(bitmap, "RobotoCondensedRegular", mS * SIZE_TEXT, BitmapFonts.text(), Graphics.FONT_XTINY);
        mFontTiny = dataFont(bitmap, "RobotoCondensedRegular", mS * SIZE_TINY, BitmapFonts.tiny(), Graphics.FONT_XTINY);
        // Text along an arc takes only a scalable font (Venu 3 has Roboto, not the condensed one):
        // without one the rows stay straight.
        mFontArc = vectorFont(["RobotoCondensedRegular", "RobotoRegular"], mS * SIZE_TINY, null);
        mCurved = mCurved && mFontArc != null;

        // The typeface picked, when the watch has a cut of it; else Bionic, else Roboto Condensed.
        // Swiss 721 and Sakkal Majalla are on few watches (not the fenix 8), Bionic not on all (FR970).
        var face = mTimeChoice;
        var name = cut(face);
        if (name == null) {
            face = hasFace(0) ? 0 : 1;
            name = cut(face);
        }
        mTimeFace = name != null ? name : FACES[face][0];
        var bitmapTime = name == null;
        mTimeGrow = face == 7 ? 1.2 : 1.0;      // Sakkal Majalla's digits are small for their size
        mTimeDy = face == 6 ? -0.055 : 0.0;     // Pridi's sit low in their line
        mTimeHalf = [0.255, 0.29, 0.27, 0.29, 0.265, 0.28, 0.26, 0.2][face];
        if (mTimeFace.equals("PridiRegular") || mTimeFace.equals("PridiSemiBoldGarmin")) {
            mTimeGrow = 1.15;                   // Pridi as most watches cut it: smaller digits, sitting level
            mTimeDy = 0.022;
            mTimeHalf = 0.227;
        }
        if (bitmapTime) {
            mTimeGrow = 1.0;
            mTimeDy = 0.0;
            mTimeHalf = 0.3;                    // the bitmap Roboto Condensed
        }

        // Shrink the time until HH:MM plus what stands beside it (seconds on the right,
        // status icons on the left) stays inside the safe area.
        var beside = mS * 0.012 + dc.getTextWidthInPixels("00", mFontText);
        // The stock time has room to spare; an enlarged one, or another typeface, is held a
        // little further from the edge.
        if (mTimeScale > 1.0 || face != 0) {
            beside += mS * 0.02;
        }
        mTimeH = mS * timeSize * mTimeScale * mTimeGrow;
        // Its digits keep their distance from the first row of fields: the dense layouts have
        // no room for a larger time, or for the tallest typefaces at full size.
        var room = mS * (mRowY[0] - [SIZE_LARGE, SIZE_VALUE, SIZE_COMPACT][mTier] * 0.36 - 0.018 - mYTime);
        if (mTimeH * mTimeHalf > room) {
            mTimeH = room / mTimeHalf;
        }
        if (bitmapTime) {
            // The largest of the bitmap sizes that fits, else the smallest; the widths come from a
            // table, so only the chosen font is loaded (the 96 KB watches have no room to try them).
            var widths = BitmapFonts.timeWidths();
            var last = BitmapFonts.timeSizes() - 1;
            var k = 0;
            var h = BitmapFonts.timeHeight(k, mS);
            while (k < last && (h > mTimeH || widths[k] / 2 + beside > safeHalf(mY0 + mS * mYTime, h * 0.3))) {
                k++;
                h = BitmapFonts.timeHeight(k, mS);
            }
            mTimeH = h;
            mFontTime = BitmapFonts.time(k);
        } else {
            for (var i = 0; i < 10; i++) {
                mFontTime = vectorFont(mTimeFace, mTimeH, Graphics.FONT_NUMBER_THAI_HOT);
                if (dc.getTextWidthInPixels("00:00", mFontTime) / 2 + beside <= safeHalf(mY0 + mS * mYTime, mTimeH * 0.3)) {
                    break;
                }
                mTimeH = mTimeH * 0.95;
            }
        }

        // Press-and-hold opens the widget behind a field through its complication (API 4.2).
        mZones = [];
        if (!(Toybox has :Complications)) {
            return;
        }
        // Targets: x range (offsets from center), row center, half height, action.
        mZones = [
            zone(-0.42, 0.0, mYDate, 0.045, Complications.COMPLICATION_TYPE_CALENDAR_EVENTS),
            zone(0.0, 0.42, mYDate, 0.045, Complications.COMPLICATION_TYPE_CURRENT_WEATHER),
            zone(-0.26, 0.04, mYDevice, 0.04, Complications.COMPLICATION_TYPE_BATTERY),
            zone(0.04, 0.26, mYDevice, 0.04, Complications.COMPLICATION_TYPE_NOTIFICATION_COUNT)
        ];
        if (mShowSun && mTopRow < 2) {
            mZones.add(zone(-0.22, 0.0, mYSun, 0.04, Complications.COMPLICATION_TYPE_SUNRISE));
            mZones.add(zone(0.0, 0.22, mYSun, 0.04, Complications.COMPLICATION_TYPE_SUNSET));
        }
        if (mChartCount > 0) {
            var above = mChartCount == 2 ? 0.05 : 0.01;   // two charts have their headings above
            mZones.add(zone(-0.34, 0.34, mYChart + (mChartH - above) / 2, (mChartH + above) / 2 + 0.01, ZONE_CHART));
        }
        for (var row = 0; row < mRowY.size(); row++) {
            for (var col = 0; col < 3; col++) {
                var x = (col - 1) * X_COL;
                mZones.add(zone(x - 0.14, x + 0.14, mRowY[row], 0.047, Fields.complication(mSlots[row * 3 + col])));
            }
        }
    }

    // The time typefaces, in the order of the setting; each with the names watches give its cuts.
    const FACES = [["BionicBold", "BionicSemiBold"], ["RobotoCondensedBold"], ["Swiss721Bold"],
                   ["RobotoCondensedRegular"], ["Swiss721Regular"], ["NotoSansSCMedium"],
                   ["PridiRegularGarmin", "PridiRegular", "PridiSemiBoldGarmin"], ["SakkalMajallaBold"]];

    // The first cut of a typeface that the watch has, or null.
    function cut(face) {
        if (Graphics has :getVectorFont) {
            var names = FACES[face];
            for (var i = 0; i < names.size(); i++) {
                if (Graphics.getVectorFont({:face => names[i], :size => 20}) != null) {
                    return names[i];
                }
            }
        }
        return null;
    }

    function hasFace(face) {
        return cut(face) != null;
    }

    // A font of the data: the scalable one, or on watches without it the bitmap one of that size.
    function dataFont(bitmap, face, size, resource, system) {
        return bitmap && resource != null ? resource : vectorFont(face, size, system);
    }

    function vectorFont(face, size, fallback) {
        if (Graphics has :getVectorFont) {
            var f = Graphics.getVectorFont({:face => face, :size => size.toNumber()});
            if (f != null) {
                return f;
            }
        }
        return fallback;
    }

    function zone(x1, x2, y, half, action) {
        return [mCx + x1 * mS, mY0 + (y - half) * mS, mCx + x2 * mS, mY0 + (y + half) * mS, action];
    }

    // Half-width a row centered on yc may use, given its half-height (all in px).
    // Beside the arcs the safe area ends at an inner circle CLEAR away from them;
    // between the arcs it runs almost to the screen edge.
    function safeHalf(yc, halfH) {
        var c = mS / 2;
        var dy = yc - mY0 - c;
        if (dy < 0) {
            dy = -dy;
        }
        dy += halfH;
        var r = c - mS * 0.02;
        if (dy >= (c - mS * mArcPen) * 0.7071 - mS * CLEAR) {
            r = c - mS * (mArcPen + CLEAR) - 1;
        }
        return dy < r ? Math.sqrt(r * r - dy * dy) : 0.0;
    }

    function onEnterSleep() as Void {
        mSleeping = true;
        WatchUi.requestUpdate();
    }

    function onExitSleep() as Void {
        mSleeping = false;
        WatchUi.requestUpdate();
    }

    // Called by the delegate. Opens the widget behind a field, or moves on to the next favourite chart.
    // Not in the 96 KB builds: layout() makes no targets there, and they need the memory.
    (:menu)
    function handlePress(x, y) {
        for (var i = 0; i < mZones.size(); i++) {
            var z = mZones[i];
            if (x >= z[0] && x <= z[2] && y >= z[1] && y <= z[3]) {
                if (z[4] == ZONE_CHART) {
                    if (!mHoldChart || mFav.size() < 2) {
                        return false;
                    }
                    mChartPos = (mChartPos + 1) % mFav.size();
                    Config.set(Opt.CHART_POS, mChartPos);
                    WatchUi.requestUpdate();
                    return true;
                }
                if (!mHoldFields) {
                    return false;
                }
                try {
                    Complications.exitTo(new Complications.Id(z[4]));
                    return true;
                } catch (e) {
                    return false;  // no widget behind this complication on this watch
                }
            }
        }
        return false;
    }

    function onUpdate(dc as Dc) as Void {
        var d = mD;
        var now = Time.now();
        d.readFast();
        Demo.apply(d);
        if (d.min != mLastMin) {
            mLastMin = d.min;
            d.readSlow();
            Demo.apply(d);
        }

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        mLowPower = mSleeping || Demo.sleeping();
        var asleep = (mLowPower && d.burnIn) || Demo.aod();   // MIP shows the whole face asleep
        if (asleep && mAod == 4) {
            Demo.ready();
            return;      // always-on shows nothing
        }
        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }
        if (mDirty) {
            layout(dc);
        }
        mSaving = mSaver > 0 && !d.charging && d.battery < (mSaver == 1 ? 15 : 30);
        palette((mNight == 1 && d.dark()) || (mNight == 2 && d.asleep()) || (mNight == 3 && d.doNotDisturb),
                asleep ? mAodGain : 255);

        // The charts on screen: the favourite the user stopped at, moved on by the auto-rotation.
        var favs = mFav.size();
        var shown = mChartCount < favs ? mChartCount : favs;
        var first = 0;
        if (shown > 0) {
            first = (mChartPos + (mRotate > 0 && !mSaving && !asleep ? d.daySeconds() / mRotate : 0)) % favs;
            var minute = now.value() / 60;
            for (var k = 0; k < shown; k++) {
                var at = (first + k) % favs;
                var chart = mCharts[at];
                if (!chart.stale(minute)) {
                    continue;
                }
                chart.type = mFav[at];
                // The watch copies the whole period into the face's memory at once: 9 KB for a day of Body
                // Battery or stress. Where that is not to spare, the fonts make room for it (FR945, 96 KB).
                if (mSpan > 28800 && chart.sensor() && System.getSystemStats().freeMemory < 20000) {
                    releaseFonts();
                }
                if (chart.load(mFav[at], mSpan, mChartColor == 1, d, minute)) {
                    break;   // walking sensor history is the costly part: one chart per frame
                }
            }
            if (mFontText == null) {
                layout(dc);   // the fonts again
            }
        }

        var timeStr;
        if (d.is24) {
            timeStr = d.hour.format(mLeadingZero ? "%02d" : "%d") + ":" + d.min.format("%02d");
        } else {
            var h12 = d.hour % 12;
            timeStr = (h12 == 0 ? 12 : h12).format("%d") + ":" + d.min.format("%02d");
        }
        var date = Gregorian.info(now, Time.FORMAT_MEDIUM);
        // [weekday, day, month, number of the month]
        var dp = Demo.date([date.day_of_week.toUpper(), date.day, date.month.toUpper(),
                            Gregorian.info(now, Time.FORMAT_SHORT).month]);
        var dateStr;
        if (mDateFormat == 1 || mDateFormat == 2) {
            dateStr = (mDateFormat == 2 ? dp[0] + " " : "") + dp[1].format("%02d") + "." + dp[3].format("%02d");
        } else {
            dateStr = dp[0] + " " + dp[1] + " " + dp[2] + (mDateFormat == 3 ? " W" + d.week() : "");
        }

        if (asleep) {
            drawAlwaysOn(dc, timeStr, dateStr, shown, first);
        } else {
            drawArcs(dc);
            drawFace(dc, timeStr, dateStr, shown, first);
        }
        Demo.ready();
    }

    // Everything but the arcs. shown, first: how many charts, starting at which favourite.
    function drawFace(dc, timeStr, dateStr, shown, first) {
        var favs = mFav.size();
        Icons.phase = mD.moonPhase();
        drawSunRow(dc);
        drawDateRow(dc, dateStr);
        drawTime(dc, timeStr);
        // All rows share one size: the smallest any of them needs.
        var rows = new [mRowY.size()];
        var tier = 0;
        for (var row = 0; row < rows.size(); row++) {
            rows[row] = rowValues(row);
            var t = rowTier(dc, row, rows[row]);
            if (t > tier) {
                tier = t;
            }
        }
        for (var row = 0; row < rows.size(); row++) {
            drawFieldRow(dc, row, 0, rows[row], tier, false);
        }
        if (shown == 2) {
            drawChartPair(dc, mCharts[first], -1);
            drawChartPair(dc, mCharts[(first + 1) % favs], 1);
        } else if (shown == 1) {
            drawChart(dc, mCharts[first]);
        }
        drawDeviceRow(dc);
    }

    // AMOLED always-on. The system blanks the screen above ~10% luminance, so the palette is
    // dimmed (mAodGain), and everything is nudged every minute against burn-in.
    function drawAlwaysOn(dc, timeStr, dateStr, shown, first) {
        var shift = (mD.min % 5 - 2) * 3;
        if (mS < 320) {
            shift = shift * 5 / 6;   // Venu Sq, 240 px: 6 px brought the battery row 0.4 px too low
        }
        if (mAod == 3) {
            // The whole face but the arcs: at the edge they cannot be nudged, and a line that
            // stays put is what burns in.
            mCx += shift;
            mOy = mY0 + shift;
            drawFace(dc, timeStr, dateStr, shown, first);
            mCx -= shift;
            mOy = mY0;
            return;
        }
        dc.setColor(mTint, T);
        dc.drawText(mCx + shift, mY0 + mS * mYTime + shift + mTimeH * mTimeDy, mFontTime, timeStr, CENTER);
        if (mAod != 2) {
            dc.setColor(C_AOD_DIM, T);
            dc.drawText(mCx + shift, mY0 + mS * mYDate + shift, mFontText, dateStr, CENTER);
        }
        if (mAod == 1) {
            var vals = rowValues(0);
            drawFieldRow(dc, 0, shift, vals, rowTier(dc, 0, vals), true);
        }
    }

    // Sets the colours of the frame: red = night mode, gain = brightness (255 = full).
    function palette(red, gain) {
        if (red == mRed && gain == mGain) {
            return;
        }
        mRed = red;
        mGain = gain;
        WHITE = shade(0xFFFFFF);
        C_TEXT = shade(0xBBBBBB);
        C_DIM = shade(0x808080);
        C_TRACK = shade(0x4A4A4A);
        C_SUN = shade(0xFFB300);
        C_RED = shade(0xFF3B30);
        C_BLUE = shade(0x35C0FF);
        C_ORANGE = shade(0xFF9500);
        C_GREEN = shade(0x34C759);
        C_PURPLE = shade(0xAF7BFF);
        C_YELLOW = shade(0xFFCC00);
        C_SKY = shade(0x5AC8FA);
        C_AOD_DIM = shade(0xD2D2D2);
        mTint = shade(mThemeColor);
        Icons.C_SUN = shade(0xFFCC00);
        Icons.C_CLOUD = C_TEXT;
        Icons.C_RAIN = C_BLUE;
        Icons.C_SNOW = WHITE;
        Icons.C_SHELL = shade(0x888888);
    }

    // A day colour as the current palette shows it.
    function shade(c) {
        var r = (c >> 16) & 0xFF;
        var g = (c >> 8) & 0xFF;
        var b = c & 0xFF;
        if (mRed) {
            // night: as bright as the colour was (a little less), but red
            var v = r > g ? r : g;
            if (b > v) {
                v = b;
            }
            r = v * 4 / 5;
            g = r / 6;
            b = r / 9;
        }
        if (mGain < 255) {
            r = r * mGain / 255;
            g = g * mGain / 255;
            b = b * mGain / 255;
        }
        return (r << 16) | (g << 8) | b;
    }

    // ---------------------------------------------------------------- helpers

    function batteryColor(pct) {
        if (pct > 50) {
            return C_GREEN;
        }
        return pct > 20 ? C_YELLOW : C_RED;
    }

    // value / goal as 0..1, 0 when either is missing
    function ratio(value, goal) {
        if (value == null || goal == null || goal <= 0) {
            return 0.0;
        }
        var f = value.toFloat() / goal;
        return f > 1.0 ? 1.0 : f;
    }

    function weatherIcon() {
        var d = mD;
        var nowSec = d.daySeconds();
        var night = d.sunrise != null && d.sunset != null && (nowSec < d.sunrise || nowSec > d.sunset);
        if (!(Toybox has :Weather) || d.condition == null) {
            return Icons.W_CLOUD;    // ... and a watch without Weather has no Weather.CONDITION_* to compare
        }
        switch (d.condition) {
            case Weather.CONDITION_CLEAR:
            case Weather.CONDITION_FAIR:
            case Weather.CONDITION_MOSTLY_CLEAR:
                return night ? Icons.MOON : Icons.W_SUN;
            case Weather.CONDITION_PARTLY_CLOUDY:
            case Weather.CONDITION_PARTLY_CLEAR:
            case Weather.CONDITION_THIN_CLOUDS:
                return night ? Icons.W_CLOUD : Icons.W_PARTLY;
            case Weather.CONDITION_RAIN:
            case Weather.CONDITION_LIGHT_RAIN:
            case Weather.CONDITION_HEAVY_RAIN:
            case Weather.CONDITION_SCATTERED_SHOWERS:
            case Weather.CONDITION_UNKNOWN_PRECIPITATION:
            case Weather.CONDITION_LIGHT_SHOWERS:
            case Weather.CONDITION_SHOWERS:
            case Weather.CONDITION_HEAVY_SHOWERS:
            case Weather.CONDITION_CHANCE_OF_SHOWERS:
            case Weather.CONDITION_DRIZZLE:
            case Weather.CONDITION_CLOUDY_CHANCE_OF_RAIN:
            case Weather.CONDITION_FREEZING_RAIN:
            case Weather.CONDITION_SQUALL:
            case Weather.CONDITION_HURRICANE:
            case Weather.CONDITION_TROPICAL_STORM:
            case Weather.CONDITION_TORNADO:
                return Icons.W_RAIN;
            case Weather.CONDITION_SNOW:
            case Weather.CONDITION_LIGHT_SNOW:
            case Weather.CONDITION_HEAVY_SNOW:
            case Weather.CONDITION_WINTRY_MIX:
            case Weather.CONDITION_LIGHT_RAIN_SNOW:
            case Weather.CONDITION_HEAVY_RAIN_SNOW:
            case Weather.CONDITION_RAIN_SNOW:
            case Weather.CONDITION_CHANCE_OF_SNOW:
            case Weather.CONDITION_CHANCE_OF_RAIN_SNOW:
            case Weather.CONDITION_CLOUDY_CHANCE_OF_SNOW:
            case Weather.CONDITION_CLOUDY_CHANCE_OF_RAIN_SNOW:
            case Weather.CONDITION_FLURRIES:
            case Weather.CONDITION_SLEET:
            case Weather.CONDITION_ICE_SNOW:
            case Weather.CONDITION_ICE:
            case Weather.CONDITION_HAIL:
                return Icons.W_SNOW;
            case Weather.CONDITION_THUNDERSTORMS:
            case Weather.CONDITION_SCATTERED_THUNDERSTORMS:
            case Weather.CONDITION_CHANCE_OF_THUNDERSTORMS:
                return Icons.W_THUNDER;
            case Weather.CONDITION_FOG:
            case Weather.CONDITION_HAZY:
            case Weather.CONDITION_MIST:
            case Weather.CONDITION_DUST:
            case Weather.CONDITION_SMOKE:
            case Weather.CONDITION_SAND:
            case Weather.CONDITION_SANDSTORM:
            case Weather.CONDITION_VOLCANIC_ASH:
            case Weather.CONDITION_HAZE:
            case Weather.CONDITION_WINDY:
                return Icons.W_FOG;
        }
        return Icons.W_CLOUD;
    }

    // ---------------------------------------------------------------- drawing

    // Width of an icon + text (+ unit) group; see drawItem.
    function itemWidth(dc, r, text, font, unit) {
        var gap = r * 0.55;
        var w = 2 * r + gap + dc.getTextWidthInPixels(text, font);
        if (unit != null) {
            w += gap * 0.5 + dc.getTextWidthInPixels(unit, mFontTiny);
        }
        return w;
    }

    // icon + text (+ dim unit), centered as a group on at = [x, y, icon half-size]
    function drawItem(dc, at, icon, color, text, font, textColor, unit) {
        var x = at[0];
        var y = at[1];
        var r = at[2];
        var gap = r * 0.55;
        var tw = dc.getTextWidthInPixels(text, font);
        var left = x - itemWidth(dc, r, text, font, unit) / 2;
        Icons.draw(dc, icon, left + r, y, r, color);
        dc.setColor(textColor, T);
        dc.drawText(left + 2 * r + gap, y, font, text, LEFT);
        if (unit != null) {
            dc.setColor(textColor == WHITE ? C_DIM : textColor, T);
            // a bitmap unit hangs a pixel lower than a vector one: by the arc ends that pixel counts
            dc.drawText(left + 2 * r + gap + tw + gap * 0.5, y + mS * 0.008 - (mBitmap ? 1 : 0), mFontTiny, unit, LEFT);
        }
    }

    // [text, unit] of the three slots of a row
    function rowValues(row) {
        var vals = new [3];
        for (var col = 0; col < 3; col++) {
            vals[col] = Fields.value(mSlots[row * 3 + col], mD);
            if (!mShowUnits) {
                vals[col][1] = null;
            }
        }
        return vals;
    }

    // Size tier a row needs: 0 = large, 1 = standard, 2 = compact, 3 = compact without units.
    // The first at which the row fits, from the layout's own (mTier) on.
    function rowTier(dc, row, vals) {
        for (var tier = mTier; tier < 3; tier++) {
            if (rowFit(dc, row, vals, tier)[1]) {
                return tier;
            }
        }
        return 3;
    }

    // [offset of the side columns from the center, whether the row fits] at a size tier.
    // It fits when neighbours keep a gap and the side fields stay inside the safe area; on a
    // row the round screen leaves less room for, the side columns move inwards.
    function rowFit(dc, row, vals, tier) {
        var font = tierFont(tier);
        var r = tierIcon(tier);
        var mid = itemWidth(dc, r, vals[1][0], font, tier < 3 ? vals[1][1] : null) / 2 + mS * 0.02;
        var side = itemWidth(dc, r, vals[0][0], font, tier < 3 ? vals[0][1] : null) / 2;
        var right = itemWidth(dc, r, vals[2][0], font, tier < 3 ? vals[2][1] : null) / 2;
        if (right > side) {
            side = right;
        }
        var dx = mS * X_COL;
        var room = safeHalf(mS * mRowY[row] + mOy, r * 1.2) - side;
        // keep a little extra from the edge: all of it when the row can afford it, else as much as it
        // can (a wide row at the bottom of a 260 px screen came within 8 px of its edge otherwise)
        if (room - mS * 0.015 >= side + mid) {
            room -= mS * 0.015;
        } else if (room > side + mid) {
            room = side + mid;
        }
        if (room < dx) {
            dx = room;
        }
        return [dx, side + mid <= dx];
    }

    function tierFont(tier) {
        return tier == 0 ? mFontValue : (tier == 1 ? mFontValueS : mFontValueC);   // 2 and 3: compact
    }

    function tierIcon(tier) {
        // three rows, and the layouts denser than that, have no room for the larger icons
        return mS * (tier == 0 && mPreset < 5 ? 0.035 : (tier < 2 ? 0.03 : 0.026));
    }

    // One row of three slots at a size tier. dim = icons in grey (the plain always-on frame);
    // shift = that frame's burn-in nudge.
    function drawFieldRow(dc, row, shift, vals, tier, dim) {
        var y = mS * mRowY[row] + shift + mOy;
        var dx = rowFit(dc, row, vals, tier)[0];
        var r = tierIcon(tier);
        var font = tierFont(tier);
        for (var col = 0; col < 3; col++) {
            var type = mSlots[row * 3 + col];
            if (type == Fields.EMPTY) {
                continue;
            }
            var color = dim ? C_AOD_DIM : (mMono ? mTint : shade(Fields.color(type)));
            var ink = WHITE;
            if (mStateColor && !dim) {
                var state = Fields.state(type, mD);
                if (state != null) {
                    ink = shade(state);
                }
            }
            drawItem(dc, [mCx + (col - 1) * dx + shift, y, r], Fields.icon(type, mD), color,
                     vals[col][0], font, ink, tier < 3 ? vals[col][1] : null);
        }
    }

    // ---------------------------------------------------------------- rows along the arcs
    //
    // A curved row is a list of parts, each [icon or null, icon colour, text, text colour,
    // gap before it in px]. They are laid side by side on a circle around the screen center,
    // as one group centered on the top (or bottom) of the screen. Text follows the circle;
    // icons stay upright.

    (:menu)
    function curvedRadius() {
        var extra = mArcPen > ARC_PEN ? mArcPen - ARC_PEN : 0;   // thicker arcs push the row in
        return mS * (R_CURVE - extra);
    }

    // The arc length a curved row may take, px.
    (:menu)
    function curvedRoom() {
        return 2 * Math.toRadians(CURVE_MAX) * curvedRadius();
    }

    (:menu)
    function curvedIcon() {
        return mS * 0.022;
    }

    (:menu)
    function curvedWidth(dc, parts) {
        var r = curvedIcon();
        var total = 0;
        for (var i = 0; i < parts.size(); i++) {
            var p = parts[i];
            total += p[4] + dc.getTextWidthInPixels(p[2], mFontArc);
            if (p[0] != null) {
                total += 2 * r + r * 0.5;
            }
        }
        return total;
    }

    // top = along the top arc (text reads clockwise), else along the bottom arc.
    (:menu)
    function drawCurved(dc, parts, top) {
        var radius = curvedRadius();
        var r = curvedIcon();
        var cy = mS / 2 + mOy;
        var sign = top ? -1 : 1;                       // the angle falls from left to right at the top
        var perPx = 180 / (Math.PI * radius);          // degrees of arc per pixel
        var angle = (top ? 90 : 270) - sign * curvedWidth(dc, parts) * perPx / 2;
        // drawRadialText takes the radius of the text's baseline: half a capital letter nearer
        // the center than the middle of the row at the top, half a letter further at the bottom.
        // At the bottom descenders point at the arc (the «д» of the days in Russian and
        // Ukrainian), so that row sits a little nearer the center.
        var base = radius + sign * mS * SIZE_TINY * 0.36 - (top ? 0 : mS * 0.006);
        var dir = top ? Graphics.RADIAL_TEXT_DIRECTION_CLOCKWISE : Graphics.RADIAL_TEXT_DIRECTION_COUNTER_CLOCKWISE;
        for (var i = 0; i < parts.size(); i++) {
            var p = parts[i];
            angle += sign * p[4] * perPx;
            if (p[0] != null) {
                var a = Math.toRadians(angle + sign * r * perPx);
                // a little nearer the center than the text: the sun icons carry an arrow on top
                var x = mCx + (radius - mS * 0.008) * Math.cos(a);
                var y = cy - (radius - mS * 0.008) * Math.sin(a);
                if (p[0] == Icons.BATTERY) {
                    Icons.battery(dc, x, y, r, mD.battery, p[1]);
                } else {
                    Icons.draw(dc, p[0], x, y, r, p[1]);
                }
                angle += sign * 2.5 * r * perPx;
            }
            dc.setColor(p[3], T);
            dc.drawRadialText(mCx, cy, mFontArc, p[2], Graphics.TEXT_JUSTIFY_LEFT, angle, base, dir);
            angle += sign * dc.getTextWidthInPixels(p[2], mFontArc) * perPx;
        }
    }

    // Draws a curved row: one of the two methods below, by name, since the 96 KB builds leave out all of
    // this (:menu). They have no scalable font to bend, so mCurved is never on there.
    function curved(row, dc, what, gap) {
        method(row).invoke(dc, what, gap);
    }

    // The top row: what = [a, b] of drawSunRow.
    (:menu)
    function curvedSunRow(dc, what, gap) {
        var a = what[0];
        var b = what[1];
        var parts = [] as Array;
        parts.add([a[0], a[1], a[2], C_TEXT, 0]);
        if (b != null) {
            parts.add([b[0], b[1], b[2], b[0] != null ? C_TEXT : C_DIM, gap]);
        }
        drawCurved(dc, parts, true);
    }

    // The device row: what = [battery colour, percent, days or null, notifications or null].
    // The days left go first when it gets too long.
    (:menu)
    function curvedDeviceRow(dc, what, gap) {
        var withDays = what[2] != null;
        for (var pass = 0; pass < 2; pass++) {
            var parts = [] as Array;
            parts.add([Icons.BATTERY, what[0], what[1], WHITE, 0]);
            if (withDays) {
                parts.add([null, 0, what[2], C_DIM, gap]);
            }
            if (what[3] != null) {
                parts.add([Icons.BUBBLE, C_BLUE, what[3], WHITE, gap * 2.5]);
            }
            if (!withDays || curvedWidth(dc, parts) <= curvedRoom()) {
                drawCurved(dc, parts, false);
                return;
            }
            withDays = false;
        }
    }

    function chartTint(chart) {
        return mMono || mChartColor == 2 ? mTint : shade(chart.color());
    }

    // A chart on its own: the metric's icon on the left, the labels on the right.
    // The plot gets narrower when the labels would otherwise leave the safe area.
    function drawChart(dc, chart) {
        var y0 = mS * mYChart + mOy;
        var h = mS * mChartH;
        var gap = mS * 0.02;
        var w = mS * CHART_W;
        // [text, y, font, colour] of each label
        var labels = [];
        if (mChartLabels == 0) {
            labels = [[chart.hi, y0 + h * 0.22, mFontTiny, C_TEXT], [chart.lo, y0 + h * 0.80, mFontTiny, C_DIM]];
            if (mChartH < CHART_H) {
                // a low chart: the two labels keep their distance and reach past its edges
                labels[0][1] = y0 + h / 2 - mS * 0.027;
                labels[1][1] = y0 + h / 2 + mS * 0.027;
            }
        } else if (mChartLabels == 1) {
            labels = [[chart.cur, y0 + h / 2, mFontText, WHITE]];
        }
        for (var i = 0; i < labels.size(); i++) {
            var l = labels[i];
            var room = 2 * (safeHalf(l[1], mS * 0.03) - gap - dc.getTextWidthInPixels(l[0], l[2]) - mS * 0.02);
            if (room < w) {
                w = room;
            }
        }
        var x0 = mCx - w / 2;
        var color = chartTint(chart);
        Icons.draw(dc, chart.icon(), x0 - mS * 0.055, y0 + h / 2, mS * 0.0255, color);
        chart.plot(dc, [x0, y0, w, h], mS, color, C_TRACK, mChartStyle, mRed || mGain < 255);
        for (var j = 0; j < labels.size(); j++) {
            var t = labels[j];
            dc.setColor(t[3], T);
            dc.drawText(x0 + w + gap, t[1], t[2], t[0], LEFT);
        }
    }

    // One of two charts side by side (side = -1 left, 1 right): a heading of icon and labels
    // above the plot, since there is no room beside it.
    function drawChartPair(dc, chart, side) {
        var x = mCx + side * mS * mPairX;
        var w = mS * mPairW - (mS < 240 ? 2 : 0);   // at 218 px the outer corner came 0.2 px too near the arc
        var color = chartTint(chart);
        var r = mS * 0.022;
        var y = mS * (mYChart - 0.033) + mOy;
        var text = "";
        if (chart.heights != null) {
            text = mChartLabels == 0 ? chart.lo + "–" + chart.hi : (mChartLabels == 1 ? chart.cur : "");
        }
        if (text.length() == 0) {
            Icons.draw(dc, chart.icon(), x, y, r, color);
        } else {
            drawItem(dc, [x, y, r], chart.icon(), color, text, mFontTiny, C_TEXT, null);
        }
        chart.plot(dc, [x - w / 2, mS * mYChart + mOy, w, mS * mChartH], mS, color, C_TRACK, mChartStyle,
                   mRed || mGain < 255);
    }

    // Top arc, left to right: the 24 h day with daylight and a dot for now, or a level.
    // Bottom arc, left to right: progress to a goal, or a level.
    // Each spans 90 degrees, which leaves the sides free for the rows.
    function drawArcs(dc) {
        var d = mD;
        var pen = mS * mArcPen;
        var r = mCx - pen / 2 - 1;
        dc.setPenWidth(pen);

        if (mTopArc == 0) {
            dc.setColor(C_TRACK, T);
            ring(dc, r, 135, -90);
            if (d.sunrise != null && d.sunset != null && d.sunset - d.sunrise > 600) {
                dc.setColor(mMono ? mTint : C_SUN, T);
                ring(dc, r, dayAngle(d.sunrise), dayAngle(d.sunset) - dayAngle(d.sunrise));
            }
            var a = Math.toRadians(dayAngle(d.daySeconds()));
            var mx = mCx + r * Math.cos(a);
            var my = mY0 + mCx - r * Math.sin(a);
            var dot = mS * ARC_PEN;
            dc.setColor(Graphics.COLOR_BLACK, T);
            dc.fillCircle(mx, my, dot * 1.2);
            dc.setColor(WHITE, T);
            dc.fillCircle(mx, my, dot * 0.8);
            dc.setPenWidth(pen);
        } else {
            // top arc values from 1 on, as those of the bottom one
            drawLevel(dc, r, 135, -1, [M_BATTERY, M_BODY, M_NONE, M_STRESS, M_STEPS, M_MINUTES, M_FLOORS, M_MOVE,
                                       M_HR, M_RECOVERY, M_RAIN, M_HUMIDITY, M_UV][mTopArc - 1]);
        }
        drawLevel(dc, r, 225, 1, mBottomArc);
    }

    // What an arc can measure: the values of the bottomArc option, in their order (tools/options.json).
    enum { M_STEPS, M_FLOORS, M_MINUTES, M_BATTERY, M_NONE, M_BODY, M_STRESS, M_MOVE,
           M_HR, M_RECOVERY, M_RAIN, M_HUMIDITY, M_UV }

    // An arc as a level: its track from angle `start`, filled in direction `sign` up to the
    // metric's share of 90 degrees.
    function drawLevel(dc, r, start, sign, metric) {
        var d = mD;
        if (metric == M_NONE) {
            return;
        }
        // Lists in the order of the enum, not a case for each: the 96 KB watches have no room for more code.
        var zones = d.hrZones;     // the last one is the top of zone 5
        var level = ratio(
            [d.steps, d.floors, d.minutes, d.battery, null, d.bodyBattery, d.stress, d.moveBar,
             d.heartRate, d.recovery, d.precip, d.humidity, d.uv][metric],
            [d.stepGoal, d.floorGoal, d.minuteGoal, 100, null, 100, 100, 5,
             zones != null && zones.size() > 0 ? zones[zones.size() - 1] : null, 96, 100, 100, 11][metric]);
        var color = [C_GREEN, C_SKY, C_ORANGE, batteryColor(d.battery), 0, C_BLUE, C_ORANGE, C_RED,
                     C_RED, C_GREEN, C_BLUE, C_BLUE, C_YELLOW][metric];
        dc.setColor(C_TRACK, T);
        ring(dc, r, start, sign * 90);
        if (90 * level >= 1) {
            dc.setColor(mMono ? mTint : color, T);
            ring(dc, r, start, sign * 90 * level);
        }
    }

    // A piece of the edge ring: from angle `start`, `sweep` degrees (negative = clockwise),
    // whole or cut into segments. A piece always starts where its 90-degree track starts
    // or lies inside it, so the segments of track and fill line up.
    function ring(dc, r, start, sweep) {
        var sign = sweep < 0 ? -1 : 1;
        var dir = sweep < 0 ? Graphics.ARC_CLOCKWISE : Graphics.ARC_COUNTER_CLOCKWISE;
        if (!mArcSegments) {
            if (sweep * sign >= 0.5) {   // start == end would draw a full circle
                dc.drawArc(mCx, mY0 + mCx, r, dir, start, start + sweep);
            }
            return;
        }
        var origin = sweep < 0 ? 135 : 225;        // where this arc's track begins
        var from = (start - origin) * sign;        // the piece, as offsets along the track
        var to = from + sweep * sign;
        for (var i = 0; i < 12; i++) {
            var a = i * 7.5 + 0.9;
            var b = (i + 1) * 7.5 - 0.9;
            if (a < from) {
                a = from;
            }
            if (b > to) {
                b = to;
            }
            if (b - a >= 0.5) {
                dc.drawArc(mCx, mY0 + mCx, r, dir, origin + sign * a, origin + sign * b);
            }
        }
    }

    function dayAngle(sec) {
        return 135 - 90.0 * sec / 86400;
    }

    // The top row: two items side by side, centered (or one).
    function drawSunRow(dc) {
        if (!mShowSun) {
            return;
        }
        var d = mD;
        var y = mS * mYSun + mOy;
        var r = mS * 0.024;
        var gap = mS * 0.035;
        // [icon, colour, text] of the left and the right item; the right one may be missing
        var a;
        var b = null;
        if (mTopRow == 1) {
            a = [Fields.icon(Fields.SUN, d), C_SUN, Fields.clock(d.sunNext(), d.is24)];
            if (d.sunrise != null && d.sunset != null) {
                var light = d.sunset - d.sunrise;
                b = [Icons.W_SUN, C_SUN, (light / 3600) + ":" + ((light % 3600) / 60).format("%02d")];
            }
        } else if (mTopRow == 2) {
            a = [Icons.GLOBE, C_SKY, Fields.value(Fields.ZONE2, d)[0]];
            b = [null, 0, "UTC" + (d.zone2 != 0 ? d.zone2.format("%+d") : "")];
        } else if (mTopRow == 3) {
            a = [Icons.MOONPHASE, C_TEXT, Fields.value(Fields.MOON, d)[0] + "%"];
        } else {
            a = [Icons.SUNRISE, C_SUN, Fields.clock(d.sunrise, d.is24)];
            b = [Icons.SUNSET, C_SUN, Fields.clock(d.sunset, d.is24)];
        }
        if (mCurved) {
            curved(:curvedSunRow, dc, [a, b], gap);
            return;
        }
        var aW = itemWidth(dc, r, a[2], mFontTiny, null);
        if (b == null) {
            drawItem(dc, [mCx, y, r], a[0], a[1], a[2], mFontTiny, C_TEXT, null);
            return;
        }
        var bW = b[0] != null ? itemWidth(dc, r, b[2], mFontTiny, null) : dc.getTextWidthInPixels(b[2], mFontTiny);
        var left = mCx - (aW + gap + bW) / 2;
        drawItem(dc, [left + aW / 2, y, r], a[0], a[1], a[2], mFontTiny, C_TEXT, null);
        if (b[0] != null) {
            drawItem(dc, [left + aW + gap + bW / 2, y, r], b[0], b[1], b[2], mFontTiny, C_TEXT, null);
        } else {
            dc.setColor(C_DIM, T);
            dc.drawText(left + aW + gap, y, mFontTiny, b[2], LEFT);
        }
    }

    // DATE  [weather icon] temp  [drop] rain%  — centered as one group
    function drawDateRow(dc, dateStr) {
        var d = mD;
        var y = mS * mYDate + mOy;
        var r = mS * 0.033;
        var gap = mS * 0.03;
        var dateW = dc.getTextWidthInPixels(dateStr, mFontText);
        var total = dateW;
        var tempStr = null;
        var tempW = 0;
        var rainStr = null;
        if (d.temp != null) {
            var t = d.temp;
            if (!d.metricTemp) {
                t = t * 9.0 / 5 + 32;
            }
            tempStr = Math.round(t).format("%d") + "°";
            tempW = dc.getTextWidthInPixels(tempStr, mFontValueS);
            total += gap + 2.4 * r + tempW;
            // the week number is the first part to give up when the row would come close to the arc
            var week = dateStr.find(" W");
            if (week != null && total > 2 * (safeHalf(y, mS * 0.045) - mS * 0.02)) {
                dateStr = dateStr.substring(0, week);
                total -= dateW;
                dateW = dc.getTextWidthInPixels(dateStr, mFontText);
                total += dateW;
            }
            // [icon, icon colour, text, text colour] of what stands beside the temperature
            var extra = null;
            if (mWeatherExtra == 0 && d.precip != null && d.precip > 0) {
                extra = [Icons.DROP, C_BLUE, d.precip.format("%d") + "%", C_BLUE];
            } else if (mWeatherExtra == 1 && d.feelsLike != null) {
                extra = [Icons.THERMO, C_ORANGE, Fields.degrees(d.feelsLike, d), C_TEXT];
            } else if (mWeatherExtra == 2 && d.high != null && d.low != null) {
                extra = [Icons.HILO, C_ORANGE, Fields.degrees(d.high, d) + "/" + Fields.degrees(d.low, d), C_TEXT];
            } else if (mWeatherExtra == 3 && d.wind != null) {
                var wind = Fields.value(Fields.WIND, d);
                extra = [Icons.WIND, C_TEXT, wind[0] + " " + wind[1], C_TEXT];
            }
            if (extra != null) {
                // it is the part to give up when the row would not fit
                var rainW = gap * 0.7 + 1.3 * r + dc.getTextWidthInPixels(extra[2], mFontText);
                if (total + rainW <= 2 * safeHalf(y, mS * 0.045)) {
                    rainStr = extra;
                    total += rainW;
                }
            }
        }

        var x = mCx - total / 2;
        dc.setColor(C_TEXT, T);
        dc.drawText(x, y, mFontText, dateStr, LEFT);
        x += dateW;
        if (tempStr != null) {
            x += gap;
            Icons.draw(dc, weatherIcon(), x + r, y, r, C_TEXT);
            x += 2.4 * r;
            dc.setColor(WHITE, T);
            dc.drawText(x, y, mFontValueS, tempStr, LEFT);
            x += tempW;
            if (rainStr != null) {
                x += gap * 0.7;
                Icons.draw(dc, rainStr[0], x + r * 0.5, y, r * 0.5, rainStr[1]);
                dc.setColor(rainStr[3], T);
                dc.drawText(x + 1.3 * r, y, mFontText, rainStr[2], LEFT);
            }
        }
    }

    function drawTime(dc, timeStr) {
        var d = mD;
        var y = mS * mYTime + mOy;
        var yDigits = y + mTimeH * mTimeDy;
        var timeW = dc.getTextWidthInPixels(timeStr, mFontTime);
        dc.setColor(mTint, T);
        if (mMinuteColor == 0) {
            dc.drawText(mCx, yDigits, mFontTime, timeStr, CENTER);
        } else {
            // hours, then the colon and minutes in their own colour, as one centered group
            var colon = timeStr.find(":");
            var hours = timeStr.substring(0, colon);
            dc.drawText(mCx - timeW / 2, yDigits, mFontTime, hours, LEFT);
            dc.setColor(mMinuteColor == 1 ? WHITE : (mMinuteColor == 2 ? C_DIM : Fields.dim(mTint)), T);
            dc.drawText(mCx - timeW / 2 + dc.getTextWidthInPixels(hours, mFontTime), yDigits, mFontTime,
                        timeStr.substring(colon, timeStr.length()), LEFT);
        }
        var half = timeW / 2 + mS * 0.012;
        var x = mCx + half;

        // Status by exception, stacked left of the time: only what needs attention, most
        // urgent first, and no more than fit beside the time. Each can be switched off.
        var icons = [];
        if (mStatus[0] && !d.phoneConnected) {
            icons.add([Icons.PHONE_OFF, C_RED]);
        }
        if (mStatus[1] && d.battery < 20 && !d.charging) {
            icons.add([Icons.BATTERY_LOW, C_RED]);
        }
        if (mStatus[2] && d.doNotDisturb) {
            icons.add([Icons.DND, C_PURPLE]);
        }
        if (mStatus[3] && d.asleep()) {
            icons.add([Icons.MOON, C_PURPLE]);
        }
        if (mStatus[4] && d.alarms > 0) {
            icons.add([Icons.ALARM, C_TEXT]);
        }
        if (mStatus[5] && d.moveBar > 0) {
            icons.add([Icons.STEPS, C_ORANGE]);
        }
        if (mStatus[6] && d.charging) {
            icons.add([Icons.BOLT, C_BLUE]);
        }
        var count = icons.size() < mMaxStatus ? icons.size() : mMaxStatus;
        var r = mS * 0.024;
        var step = r * 2.6;
        var top = y - (count - 1) * step / 2;
        for (var i = 0; i < count; i++) {
            Icons.draw(dc, icons[i][0], mCx - half - r, top + i * step, r, icons[i][1]);
        }

        // Seconds: not while the watch sleeps (always-on, or a MIP face in low power: both are
        // redrawn once a minute) and not while saving battery.
        if (mSeconds && !mSaving && mGain == 255 && !mLowPower) {
            dc.setColor(C_TEXT, T);
            dc.drawText(x, y - mTimeH * 0.2, mFontText, d.sec.format("%02d"), LEFT);
        }
        if (!d.is24) {
            dc.setColor(C_DIM, T);
            dc.drawText(x, y + mTimeH * 0.2, mFontTiny, d.hour < 12 ? "AM" : "PM", LEFT);
        }
    }

    // [battery] 78% 12д   [bubble] 3 — centered as one group
    function drawDeviceRow(dc) {
        var d = mD;
        var y = mS * mYDevice + mOy;
        var r = mS * 0.03;
        var gap = mS * 0.016;
        var pctStr = d.battery.format("%d") + "%";
        var daysStr = null;
        if (d.batteryDays != null) {
            daysStr = d.batteryDays.format("%d") + Fields.unit(Fields.U_D);
        }
        var count = d.notifications;
        var countStr = count > 0 ? count.toString() : null;
        var battery = d.charging ? C_BLUE : batteryColor(d.battery);

        if (mCurved) {
            curved(:curvedDeviceRow, dc, [battery, pctStr, daysStr, countStr], gap);
            return;
        }

        var pctW = dc.getTextWidthInPixels(pctStr, mFontText);
        var daysW = daysStr != null ? dc.getTextWidthInPixels(daysStr, mFontTiny) : 0;
        var total = 2.1 * r + gap + pctW;
        if (countStr != null) {
            total += gap * 2.5 + 1.6 * r + gap * 0.6 + dc.getTextWidthInPixels(countStr, mFontText);
        }
        if (daysStr != null) {
            // the days left are the part to give up when the row would not fit
            if (total + gap + daysW <= 2 * safeHalf(y, r * 1.1)) {
                total += gap + daysW;
            } else {
                daysStr = null;
            }
        }

        // safeHalf() keeps CLEAR from the arc, less than the 18 px (at 416) of tools/check.py: at its widest
        // ("78% 9d", 3 notifications) the row stood up to 0.6 px too near, so there it goes up a pixel.
        // Below 320 px it has that pixel to spare, and in always-on (mGain < 255) there is no arc.
        if (mS >= 320 && mGain == 255 && total > 2 * safeHalf(y, r * 1.1) - mS * 0.008) {
            y -= 1;
        }

        var x = mCx - total / 2;
        Icons.battery(dc, x + r, y, r, d.battery, battery);
        x += 2.1 * r + gap;
        dc.setColor(WHITE, T);
        dc.drawText(x, y, mFontText, pctStr, LEFT);
        x += pctW;
        if (daysStr != null) {
            x += gap;
            dc.setColor(C_DIM, T);
            dc.drawText(x, y + mS * 0.004, mFontTiny, daysStr, LEFT);
            x += daysW;
        }
        if (countStr != null) {
            x += gap * 2.5;
            Icons.draw(dc, Icons.BUBBLE, x + r * 0.8, y, r * 0.8, C_BLUE);
            dc.setColor(WHITE, T);
            dc.drawText(x + 1.6 * r + gap * 0.6, y, mFontText, countStr, LEFT);
        }
    }
}
