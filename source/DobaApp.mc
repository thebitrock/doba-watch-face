import Toybox.Application;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

class DobaApp extends Application.AppBase {

    var mFace = null;

    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        mFace = new DobaView();
        return [ mFace, new DobaDelegate(mFace) ];
    }

    // On-watch settings, reached from the watch's own watch face menu. The watches with 96 KB are
    // built without it (monkey.jungle leaves out (:menu)): it takes 12 KB, and they are set up
    // from the phone.
    (:menu)
    function getSettingsView() {
        return [ SettingsUi.root(System.getDeviceSettings().requiresBurnInProtection), new MenuDelegate() ];
    }

    // Settings were changed on the phone (Connect IQ / Garmin Connect).
    function onSettingsChanged() as Void {
        Config.set(Opt.CHART_POS, 0);   // back to the first favourite chart, which may be a new one
        if (mFace != null) {
            mFace.onNewSettings();
        }
        WatchUi.requestUpdate();
    }
}

// Press and hold on the watch face: the view decides what is under the finger.
class DobaDelegate extends WatchUi.WatchFaceDelegate {

    var mView;

    function initialize(view) {
        WatchFaceDelegate.initialize();
        mView = view;
    }

    (:menu)
    function onPress(clickEvent) {
        var xy = clickEvent.getCoordinates();
        return mView.handlePress(xy[0], xy[1]);
    }
}
