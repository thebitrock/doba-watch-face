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
        var v = Application.Properties.getValue(Opt.KEYS[key]);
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

    function set(key, value) {
        Application.Properties.setValue(Opt.KEYS[key], Opt.SIZES[key] == 0 ? value == 1 : value);
    }
}
