import Toybox.Lang;
import Toybox.Math;
import Toybox.WatchUi;

// The bitmap fonts of the watches without Roboto Condensed as a scalable font (Venu 2 and 3,
// vivoactive 5, Forerunner 255, the Instinct AMOLED...), drawn by tools/fonts.py for each screen
// width. monkey.jungle gives those watches fonts/<width>/ and leaves (:vectorfonts) out; every
// other watch leaves (:bitmapfonts) out and gets the functions that return nothing.

(:bitmapfonts)
module BitmapFonts {
    // the heights the time is drawn at, shares of the screen width (TIME in tools/fonts.py)
    const TIME = [0.47, 0.43, 0.39, 0.36, 0.33, 0.31, 0.28, 0.25, 0.22];

    function value() {
        return WatchUi.loadResource(Rez.Fonts.Value);
    }

    function compact() {
        return WatchUi.loadResource(Rez.Fonts.Compact);
    }

    function large() {
        return WatchUi.loadResource(Rez.Fonts.Large);
    }

    function text() {
        return WatchUi.loadResource(Rez.Fonts.Text);
    }

    function tiny() {
        return WatchUi.loadResource(Rez.Fonts.Tiny);
    }

    function timeSizes() {
        return TIME.size();
    }

    // The height of time size i on a screen w px wide, and the width of "00:00" there (all sizes).
    function timeHeight(i, w) {
        return Math.round(w * TIME[i]);
    }

    function timeWidths() {
        return WatchUi.loadResource(Rez.JsonData.TimeWidths);
    }

    function time(i) {
        var ids = [Rez.Fonts.Time0, Rez.Fonts.Time1, Rez.Fonts.Time2, Rez.Fonts.Time3, Rez.Fonts.Time4,
                   Rez.Fonts.Time5, Rez.Fonts.Time6, Rez.Fonts.Time7, Rez.Fonts.Time8];
        return WatchUi.loadResource(ids[i]);
    }
}

(:vectorfonts)
module BitmapFonts {
    function value() {
        return null;
    }

    function compact() {
        return null;
    }

    function large() {
        return null;
    }

    function text() {
        return null;
    }

    function tiny() {
        return null;
    }

    function timeSizes() {
        return 0;
    }

    function timeHeight(i, w) {
        return 0;
    }

    function timeWidths() {
        return null;
    }

    function time(i) {
        return null;
    }
}
