import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class refApp extends Application.AppBase {

    private var _controller as MatchController?;

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Dictionary?) as Void {
    }

    function getInitialView() {
        var controller = new MatchController();
        _controller = controller;
        return [new RefView(controller), new RefDelegate(controller)];
    }
}
