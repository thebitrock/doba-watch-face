import Toybox.Application;
import Toybox.Lang;

// Reads and writes the user options listed in Opt (generated from tools/options.json).
// Each option is an app property, so it can be edited both in the Connect IQ phone app and
// from the on-watch menu (Settings.mc). A value is an index into the option's list of values,
// or 1 / 0 for a boolean.
module Config {

    function get(key) {
        var demo = Demo.config(key);
        if (demo != null) {
            return demo;
        }
        var v = key == Opt.CHART_POS ? Application.Storage.getValue(Opt.KEYS[key])
                                     : Application.Properties.getValue(Opt.KEYS[key]);
        if (v instanceof Lang.Boolean) {
            return v ? 1 : 0;
        }
        // The value may come from the phone: anything outside the list falls back to the default.
        if (!(v instanceof Lang.Number) || v < 0 || v >= Opt.SIZES[key]) {
            return Opt.DEFAULTS[key];
        }
        return v;
    }

    // The user's own theme colour: six hex digits typed in the phone settings (a leading # is
    // fine); white when the text is anything else.
    function customColor() {
        var text = Demo.text("customColor");
        if (text == null) {
            text = Application.Properties.getValue("customColor");
        }
        if (text instanceof Lang.String) {
            if (text.length() == 7 && text.substring(0, 1).equals("#")) {
                text = text.substring(1, 7);
            }
            if (text.length() == 6) {
                var color = text.toNumberWithBase(16);
                if (color != null) {
                    return color;
                }
            }
        }
        return 0xFFFFFF;
    }

    // Applies the preset picked in the settings and clears the pick: that list works as a button.
    function applyPreset() {
        var pick = get(Opt.PRESET);
        if (pick == 0) {
            return;
        }
        var sets = Opt.preset(pick);
        if (sets == null) {
            for (var key = 0; key < Opt.COUNT; key++) {
                set(key, Opt.DEFAULTS[key]);
            }
        } else {
            for (var i = 0; i < sets.size(); i += 2) {
                set(sets[i], sets[i + 1]);
            }
        }
        set(Opt.PRESET, 0);
    }

    // The face's own state (Opt's hidden option) goes to Storage, not to the properties: those belong
    // to the phone settings, and a property without a setting can be lost when the phone saves them.
    function set(key, value) {
        if (key == Opt.CHART_POS) {
            Application.Storage.setValue(Opt.KEYS[key], value);
        } else {
            Application.Properties.setValue(Opt.KEYS[key], Opt.SIZES[key] == 0 ? value == 1 : value);
        }
    }
}

// monkeyc -t builds it in; run with `monkeydo <prg> <device> -t`.
(:test)
function testOwnStateInStorage(logger) {
    Config.set(Opt.CHART_POS, 2);
    Config.set(Opt.THEME, 5);
    try {
        Application.Properties.getValue("chartPos");
        return false;                       // still a property
    } catch (e) {
    }
    return Config.get(Opt.CHART_POS) == 2 && Application.Storage.getValue("chartPos") == 2
        && Config.get(Opt.THEME) == 5;
}

// Every watch with scalable Roboto Condensed has a cut of Pridi too, under one of three names.
(:test)
function testPridiOnEveryWatch(logger) {
    var view = new DobaView();
    return !view.hasFace(1) || view.hasFace(6);
}

// A fenix 5 keeps no body battery history and cannot work out sun times: the defaults that would
// stand empty for good give way. monkeyc -t builds it in; run with `monkeydo <prg> <device> -t`.
(:test)
function testNothingTheWatchCanNeverShow(logger) {
    var view = new DobaView();
    var ok = true;
    if (!(Toybox.SensorHistory has :getBodyBatteryHistory)) {
        ok = view.mSlots.indexOf(Fields.BODY) < 0 && view.mFav.indexOf(Chart.BODY) < 0;
    }
    var sun = (Toybox has :Complications) || ((Toybox has :Weather) && (Toybox.Weather has :getSunrise));
    return ok && (sun || view.mTopRow >= 2);
}

// Coming back to the face keeps the charts' history on screen; new settings let go of it, or a
// 96 KB watch would hold the old history while it loads the new layout.
(:test)
function testOnlyNewSettingsDropTheHistory(logger) {
    var view = new DobaView();
    view.mCharts[0].vals = [1];
    view.loadConfig();
    var kept = view.mCharts[0].vals != null;
    view.onNewSettings();
    return kept && view.mCharts[0].vals == null;
}
