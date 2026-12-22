import Toybox.Lang;
import Toybox.WatchUi;

class RefDelegate extends WatchUi.BehaviorDelegate {
    private var _controller as MatchController;

    function initialize(controller as MatchController) {
        BehaviorDelegate.initialize();
        _controller = controller;
    }

    function onSelect() as Boolean {
        if (_controller.hasSecondYellowAlert()) {
            _controller.clearSecondYellowAlert();
            return true;
        }
        _controller.toggleStartPause();
        return true;
    }

    function onNextPage() as Boolean {
        if (_controller.hasSecondYellowAlert()) {
            _controller.clearSecondYellowAlert();
            return true;
        }
        var state = _controller.getState();
        if (state == STATE_SELECT_HALF) {
            _controller.cycleHalfDuration(1);
            return true;
        }
        if (state == STATE_FIRST_HALF || state == STATE_SECOND_HALF || state == STATE_HALF_TIME) {
            var view = new LiveGoalsView(_controller);
            WatchUi.pushView(view, new LiveGoalsDelegate(_controller, view), WatchUi.SLIDE_UP);
            return true;
        }
        return false;
    }

    function onPreviousPage() as Boolean {
        if (_controller.hasSecondYellowAlert()) {
            _controller.clearSecondYellowAlert();
            return true;
        }
        if (_controller.getState() == STATE_SELECT_HALF) {
            _controller.cycleHalfDuration(-1);
            return true;
        }
        return false;
    }

    function onBack() as Boolean {
        if (_controller.hasSecondYellowAlert()) {
            _controller.clearSecondYellowAlert();
            return true;
        }
        return _controller.handleBackAction();
    }

    function onMenu() as Boolean {
        if (_controller.hasSecondYellowAlert()) {
            _controller.clearSecondYellowAlert();
            return true;
        }
        return _controller.openEventWizard();
    }
}
