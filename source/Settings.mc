import Toybox.Lang;
import Toybox.WatchUi;

// On-watch settings: Doba > group > option > list of values. Opened by the system through
// DobaApp.getSettingsView(); every pick is saved at once (Config.set). The tree comes from
// Opt, so it always matches what the phone shows (resources/settings/settings.xml).
(:menu)
module SettingsUi {

    // burnIn: the screen needs an always-on frame (AMOLED). A MIP face stays whole while the watch
    // sleeps, so it gets no always-on settings.
    function root(burnIn) {
        var menu = new WatchUi.Menu2({:title => Rez.Strings.AppName});
        for (var group = 0; group < Opt.GROUPS; group++) {
            if (!burnIn && Opt.groupKeys(group).indexOf(Opt.AOD) >= 0) {
                continue;
            }
            // negative ids are groups, the rest are option keys
            menu.addItem(new WatchUi.MenuItem(Opt.groupTitle(group), null, -1 - group, null));
        }
        return menu;
    }

    // The options of one group: booleans as switches, the rest showing their current value.
    function group(index) {
        var menu = new WatchUi.Menu2({:title => Opt.groupTitle(index)});
        var keys = Opt.groupKeys(index);
        for (var i = 0; i < keys.size(); i++) {
            var key = keys[i];
            if (Opt.SIZES[key] == 0) {
                menu.addItem(new WatchUi.ToggleMenuItem(Opt.title(key), null, key, Config.get(key) == 1, null));
            } else {
                menu.addItem(new WatchUi.MenuItem(Opt.title(key), Opt.values(key)[Config.get(key)], key, null));
            }
        }
        return menu;
    }

    // The values of one option; opens with the current one in focus.
    function choice(key) {
        var menu = new WatchUi.Menu2({:title => Opt.title(key)});
        var names = Opt.values(key);
        var order = Opt.order(key);
        var current = Config.get(key);
        for (var i = 0; i < names.size(); i++) {
            var value = order != null ? order[i] : i;
            menu.addItem(new WatchUi.MenuItem(names[value], null, value, null));
            if (value == current) {
                menu.setFocus(i);
            }
        }
        return menu;
    }
}

(:menu)
class MenuDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item) {
        var id = item.getId() as Number;
        if (item instanceof WatchUi.ToggleMenuItem) {
            Config.set(id, item.isEnabled() ? 1 : 0);
        } else if (id < 0) {
            WatchUi.pushView(SettingsUi.group(-1 - id), new MenuDelegate(), WatchUi.SLIDE_LEFT);
        } else {
            WatchUi.pushView(SettingsUi.choice(id), new ChoiceDelegate(id, item), WatchUi.SLIDE_LEFT);
        }
    }
}

(:menu)
class ChoiceDelegate extends WatchUi.Menu2InputDelegate {

    var mKey;
    var mRow;  // the row of the parent menu that shows this option

    function initialize(key, row) {
        Menu2InputDelegate.initialize();
        mKey = key;
        mRow = row;
    }

    function onSelect(item) {
        var index = item.getId() as Number;
        Config.set(mKey, index);
        if (mKey == Opt.PRESET) {
            Config.applyPreset();
            index = 0;
        } else if (mKey >= Opt.CHART && mKey <= Opt.CHART3) {
            Config.set(Opt.CHART_POS, mKey - Opt.CHART);   // show the favourite that was just changed
        }
        mRow.setSubLabel(Opt.values(mKey)[index]);
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

// monkeyc -t builds it in; run with `monkeydo <prg> <device> -t`.
(:test, :menu)
function testNoAlwaysOnMenuWithoutBurnIn(logger) {
    var aod = 0;
    while (Opt.groupKeys(aod).indexOf(Opt.AOD) < 0) {
        aod++;
    }
    // AMOLED lists the group, MIP (no burn-in, no always-on frame) does not
    return SettingsUi.root(true).findItemById(-1 - aod) >= 0 && SettingsUi.root(false).findItemById(-1 - aod) == -1;
}
