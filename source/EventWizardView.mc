import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

enum {
    STEP_TEAM,
    STEP_EVENT,
    STEP_REASON,
    STEP_TENS,
    STEP_UNITS
}

class EventWizardView extends WatchUi.View {

    private var _controller as MatchController;
    private var _step = STEP_TEAM;

    private var _team = MatchEvents.TEAM_HOME;
    private var _eventType = MatchEvents.EVENT_GOAL;
    private var _reasonIdx = 0;

    private var _tens = 1;
    private var _units = 0;

    function initialize(controller as MatchController) {
        View.initialize();
        _controller = controller;
    }

    private function getPlayerNumber() as Number {
        var num = (_tens * 10) + _units;
        return (num < 1) ? 1 : num;
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var width = dc.getWidth();
        var height = dc.getHeight();
        var centerX = width / 2;

        var title = "";
        var value = "";

        if (_step == STEP_TEAM) {
            title = "DRUZYNA";
            value = (_team == MatchEvents.TEAM_HOME) ? "GOSPODARZE" : "GOSCIE";
        } else if (_step == STEP_EVENT) {
            title = "ZDARZENIE";
            if (_eventType == MatchEvents.EVENT_GOAL) { value = "GOL"; }
            else if (_eventType == MatchEvents.EVENT_YELLOW) { value = "ZOLTA"; }
            else { value = "CZERWONA"; }
        } else if (_step == STEP_REASON) {
            title = (_eventType == MatchEvents.EVENT_YELLOW) ? "OPIS (ZOLTA)" : "OPIS (CZERW.)";
            var reasons = (_eventType == MatchEvents.EVENT_YELLOW)
                ? MatchEvents.YELLOW_REASONS
                : MatchEvents.RED_REASONS;
            value = reasons[_reasonIdx];
        } else if (_step == STEP_TENS) {
            title = "DZIESIATKI";
            value = _tens.format("%d") + "_";
        } else if (_step == STEP_UNITS) {
            title = "JEDNOSCI";
            value = _tens.format("%d") + _units.format("%d");
        }

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, height * 0.22, Graphics.FONT_SMALL, title, Graphics.TEXT_JUSTIFY_CENTER);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        var isNumberStep = (_step == STEP_TENS || _step == STEP_UNITS);
        var valueFont = isNumberStep ? Graphics.FONT_NUMBER_HOT : Graphics.FONT_MEDIUM;
        dc.drawText(centerX, height * 0.48, valueFont, value, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        var hint2 = (_step == STEP_UNITS) ? "SEL: ZAPISZ" : "SEL: DALEJ";
        dc.drawText(centerX, height * 0.74, Graphics.FONT_XTINY, "UP/DN: ZMIEN", Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(centerX, height * 0.83, Graphics.FONT_XTINY, hint2, Graphics.TEXT_JUSTIFY_CENTER);
    }

    private function wrapDigit(val as Number, delta as Number) as Number {
        var next = (val + delta) % 10;
        if (next < 0) { next += 10; }
        return next;
    }

    function changeSelection(delta as Number) as Void {
        if (_step == STEP_TEAM) {
            _team = (_team == MatchEvents.TEAM_HOME) ? MatchEvents.TEAM_AWAY : MatchEvents.TEAM_HOME;
        } else if (_step == STEP_EVENT) {
            var nextType = (_eventType + delta) % 3;
            if (nextType < 0) { nextType += 3; }
            _eventType = nextType;
            _reasonIdx = 0;
        } else if (_step == STEP_REASON) {
            var reasons = (_eventType == MatchEvents.EVENT_YELLOW)
                ? MatchEvents.YELLOW_REASONS
                : MatchEvents.RED_REASONS;
            var count = reasons.size();
            var nextIdx = (_reasonIdx + delta) % count;
            if (nextIdx < 0) { nextIdx += count; }
            _reasonIdx = nextIdx;
        } else if (_step == STEP_TENS) {
            _tens = wrapDigit(_tens, delta);
        } else if (_step == STEP_UNITS) {
            _units = wrapDigit(_units, delta);
        }
        WatchUi.requestUpdate();
    }

    function nextStep() as Boolean {
        if (_step == STEP_TEAM) {
            _step = STEP_EVENT;
        } else if (_step == STEP_EVENT) {
            _step = (_eventType == MatchEvents.EVENT_GOAL) ? STEP_TENS : STEP_REASON;
        } else if (_step == STEP_REASON) {
            _step = STEP_TENS;
        } else if (_step == STEP_TENS) {
            _step = STEP_UNITS;
        } else if (_step == STEP_UNITS) {
            var reasonToSave = (_eventType == MatchEvents.EVENT_GOAL) ? -1 : _reasonIdx;
            _controller.recordEvent(_team, _eventType, reasonToSave, getPlayerNumber());
            return true;
        }
        WatchUi.requestUpdate();
        return false;
    }

    function prevStep() as Boolean {
        if (_step == STEP_TEAM) {
            return true;
        } else if (_step == STEP_EVENT) {
            _step = STEP_TEAM;
        } else if (_step == STEP_REASON) {
            _step = STEP_EVENT;
        } else if (_step == STEP_TENS) {
            _step = (_eventType == MatchEvents.EVENT_GOAL) ? STEP_EVENT : STEP_REASON;
        } else if (_step == STEP_UNITS) {
            _step = STEP_TENS;
        }
        WatchUi.requestUpdate();
        return false;
    }
}

class EventWizardDelegate extends WatchUi.BehaviorDelegate {
    private var _view as EventWizardView;

    function initialize(view as EventWizardView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onNextPage() as Boolean {
        _view.changeSelection(1);
        return true;
    }

    function onPreviousPage() as Boolean {
        _view.changeSelection(-1);
        return true;
    }

    function onSelect() as Boolean {
        if (_view.nextStep()) {
            WatchUi.popView(WatchUi.SLIDE_DOWN);
        }
        return true;
    }

    function onBack() as Boolean {
        if (_view.prevStep()) {
            WatchUi.popView(WatchUi.SLIDE_DOWN);
        }
        return true;
    }
}
