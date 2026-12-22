import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class LiveGoalsView extends WatchUi.View {

    private var _controller as MatchController;

    function initialize(controller as MatchController) {
        View.initialize();
        _controller = controller;
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var width = dc.getWidth();
        var height = dc.getHeight();
        var centerX = width / 2;

        var events = _controller.getEvents();
        var homeGoals = 0;
        var awayGoals = 0;
        var goalLines = [] as Array<String>;

        for (var i = 0; i < events.size(); i++) {
            var ev = events[i];
            if (ev.type == MatchEvents.EVENT_GOAL) {
                if (ev.team == MatchEvents.TEAM_HOME) {
                    homeGoals++;
                } else {
                    awayGoals++;
                }
                var teamTag = (ev.team == MatchEvents.TEAM_HOME) ? "G" : "W";
                goalLines.add(MatchEvents.formatMinute(ev) + " " + teamTag + " #" + ev.playerNumber.format("%d"));
            }
        }

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, height * 0.13, Graphics.FONT_SMALL, "BRAMKI", Graphics.TEXT_JUSTIFY_CENTER);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            centerX,
            height * 0.27,
            Graphics.FONT_MEDIUM,
            homeGoals.format("%d") + " : " + awayGoals.format("%d"),
            Graphics.TEXT_JUSTIFY_CENTER
        );

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        if (goalLines.size() == 0) {
            dc.drawText(centerX, height * 0.50, Graphics.FONT_XTINY, "Brak goli", Graphics.TEXT_JUSTIFY_CENTER);
        } else {
            var startIdx = (goalLines.size() > 3) ? (goalLines.size() - 3) : 0;
            var yPos = [0.45, 0.54, 0.63];
            var row = 0;
            for (var i = startIdx; i < goalLines.size(); i++) {
                dc.drawText(centerX, height * yPos[row], Graphics.FONT_XTINY, goalLines[i], Graphics.TEXT_JUSTIFY_CENTER);
                row++;
            }
        }

        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, height * 0.75, Graphics.FONT_XTINY, "UP/DN: EKRANY", Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(centerX, height * 0.84, Graphics.FONT_XTINY, "SEL: LISTA / USUN", Graphics.TEXT_JUSTIFY_CENTER);
    }
}

class LiveGoalsDelegate extends WatchUi.BehaviorDelegate {

    private var _controller as MatchController;

    function initialize(controller as MatchController, view as LiveGoalsView) {
        BehaviorDelegate.initialize();
        _controller = controller;
    }

    function onPreviousPage() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        return true;
    }

    function onNextPage() as Boolean {
        var nextView = new LiveCardsView(_controller, MatchEvents.EVENT_YELLOW);
        WatchUi.switchToView(nextView, new LiveCardsDelegate(_controller, nextView, MatchEvents.EVENT_YELLOW), WatchUi.SLIDE_UP);
        return true;
    }

    function onSelect() as Boolean {
        var picker = new LiveEventDeleteView(_controller, MatchEvents.EVENT_GOAL);
        WatchUi.pushView(picker, new LiveEventDeleteDelegate(picker), WatchUi.SLIDE_UP);
        return true;
    }

    function onBack() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        return true;
    }

    function onMenu() as Boolean {
        return _controller.openEventWizard();
    }
}

class LiveCardsView extends WatchUi.View {

    private var _controller as MatchController;
    private var _cardType as Number;

    function initialize(controller as MatchController, cardType as Number) {
        View.initialize();
        _controller = controller;
        _cardType = cardType;
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var width = dc.getWidth();
        var height = dc.getHeight();
        var centerX = width / 2;

        var isYellow = (_cardType == MatchEvents.EVENT_YELLOW);
        var title = isYellow ? "ZOLTE KARTKI" : "CZERWONE KARTKI";

        var events = _controller.getEvents();
        var cardLines = [] as Array<String>;

        for (var i = 0; i < events.size(); i++) {
            var ev = events[i];
            if (ev.type == _cardType) {
                var teamTag = (ev.team == MatchEvents.TEAM_HOME) ? "G" : "W";
                cardLines.add(MatchEvents.formatMinute(ev) + " " + teamTag + " #" + ev.playerNumber.format("%d"));
            }
        }

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, height * 0.13, Graphics.FONT_SMALL, title, Graphics.TEXT_JUSTIFY_CENTER);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, height * 0.27, Graphics.FONT_MEDIUM, cardLines.size().format("%d"), Graphics.TEXT_JUSTIFY_CENTER);

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        if (cardLines.size() == 0) {
            dc.drawText(centerX, height * 0.50, Graphics.FONT_XTINY, "Brak kartek", Graphics.TEXT_JUSTIFY_CENTER);
        } else {
            var startIdx = (cardLines.size() > 3) ? (cardLines.size() - 3) : 0;
            var yPos = [0.45, 0.54, 0.63];
            var row = 0;
            for (var i = startIdx; i < cardLines.size(); i++) {
                dc.drawText(centerX, height * yPos[row], Graphics.FONT_XTINY, cardLines[i], Graphics.TEXT_JUSTIFY_CENTER);
                row++;
            }
        }

        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, height * 0.75, Graphics.FONT_XTINY, "UP/DN: EKRANY", Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(centerX, height * 0.84, Graphics.FONT_XTINY, "SEL: LISTA / USUN", Graphics.TEXT_JUSTIFY_CENTER);
    }
}

class LiveCardsDelegate extends WatchUi.BehaviorDelegate {

    private var _controller as MatchController;
    private var _cardType as Number;

    function initialize(controller as MatchController, view as LiveCardsView, cardType as Number) {
        BehaviorDelegate.initialize();
        _controller = controller;
        _cardType = cardType;
    }

    function onPreviousPage() as Boolean {
        if (_cardType == MatchEvents.EVENT_RED) {
            var nextView = new LiveCardsView(_controller, MatchEvents.EVENT_YELLOW);
            WatchUi.switchToView(nextView, new LiveCardsDelegate(_controller, nextView, MatchEvents.EVENT_YELLOW), WatchUi.SLIDE_DOWN);
        } else {
            var goalsView = new LiveGoalsView(_controller);
            WatchUi.switchToView(goalsView, new LiveGoalsDelegate(_controller, goalsView), WatchUi.SLIDE_DOWN);
        }
        return true;
    }

    function onNextPage() as Boolean {
        if (_cardType == MatchEvents.EVENT_YELLOW) {
            var nextView = new LiveCardsView(_controller, MatchEvents.EVENT_RED);
            WatchUi.switchToView(nextView, new LiveCardsDelegate(_controller, nextView, MatchEvents.EVENT_RED), WatchUi.SLIDE_UP);
        } else {
            WatchUi.popView(WatchUi.SLIDE_DOWN);
        }
        return true;
    }

    function onSelect() as Boolean {
        var picker = new LiveEventDeleteView(_controller, _cardType);
        WatchUi.pushView(picker, new LiveEventDeleteDelegate(picker), WatchUi.SLIDE_UP);
        return true;
    }

    function onBack() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        return true;
    }

    function onMenu() as Boolean {
        return _controller.openEventWizard();
    }
}

class LiveEventDeleteView extends WatchUi.View {

    private var _controller as MatchController;
    private var _eventType as Number;
    private var _indices as Array<Number> = [];
    private var _selectedIdx = 0;
    private var _confirm = false;

    function initialize(controller as MatchController, eventType as Number) {
        View.initialize();
        _controller = controller;
        _eventType = eventType;
        rebuildIndices();
    }

    function rebuildIndices() as Void {
        _indices = [];
        var events = _controller.getEvents();
        for (var i = 0; i < events.size(); i++) {
            if (events[i].type == _eventType) {
                _indices.add(i);
            }
        }
        if (_selectedIdx >= _indices.size()) {
            _selectedIdx = (_indices.size() > 0) ? (_indices.size() - 1) : 0;
        }
    }

    function isConfirming() as Boolean {
        return _confirm;
    }

    function cancelConfirm() as Void {
        _confirm = false;
        WatchUi.requestUpdate();
    }

    function move(delta as Number) as Void {
        if (_indices.size() == 0) { return; }
        var count = _indices.size();
        _selectedIdx = (_selectedIdx + delta) % count;
        if (_selectedIdx < 0) { _selectedIdx += count; }
        _confirm = false;
        WatchUi.requestUpdate();
    }

    function confirmOrDelete() as Boolean {
        rebuildIndices();
        if (_indices.size() == 0) {
            return true;
        }
        if (!_confirm) {
            _confirm = true;
            WatchUi.requestUpdate();
            return false;
        }

        _controller.removeEventAt(_indices[_selectedIdx]);
        _confirm = false;
        rebuildIndices();
        WatchUi.requestUpdate();
        return (_indices.size() == 0);
    }

    private function formatRow(ev as MatchEvent) as String {
        var teamTag = (ev.team == MatchEvents.TEAM_HOME) ? "G" : "W";
        var line = MatchEvents.formatMinute(ev) + " " + teamTag + " #" + ev.playerNumber.format("%d");
        if (ev.type == MatchEvents.EVENT_YELLOW && ev.reasonIdx >= 0 && ev.reasonIdx < MatchEvents.YELLOW_REASONS.size()) {
            line += " " + MatchEvents.YELLOW_REASONS[ev.reasonIdx];
        } else if (ev.type == MatchEvents.EVENT_RED && ev.reasonIdx >= 0 && ev.reasonIdx < MatchEvents.RED_REASONS.size()) {
            line += " " + MatchEvents.RED_REASONS[ev.reasonIdx];
        }
        return line;
    }

    function onUpdate(dc as Dc) as Void {
        rebuildIndices();

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var width = dc.getWidth();
        var height = dc.getHeight();
        var centerX = width / 2;

        var title = "USUN GOL";
        if (_eventType == MatchEvents.EVENT_YELLOW) { title = "USUN ZOLTA"; }
        else if (_eventType == MatchEvents.EVENT_RED) { title = "USUN CZERW."; }

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, height * 0.12, Graphics.FONT_SMALL, title, Graphics.TEXT_JUSTIFY_CENTER);

        if (_indices.size() == 0) {
            dc.drawText(centerX, height * 0.48, Graphics.FONT_XTINY, "Brak wpisow", Graphics.TEXT_JUSTIFY_CENTER);
        } else {
            var counterStr = (_selectedIdx + 1).format("%d") + "/" + _indices.size().format("%d");
            dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
            dc.drawText(centerX, height * 0.22, Graphics.FONT_XTINY, counterStr, Graphics.TEXT_JUSTIFY_CENTER);

            var events = _controller.getEvents();
            var startIdx = 0;
            if (_indices.size() > 3) {
                startIdx = _selectedIdx - 1;
                if (startIdx < 0) { startIdx = 0; }
                if (startIdx + 3 > _indices.size()) { startIdx = _indices.size() - 3; }
            }

            var yCenters = [0.39, 0.50, 0.61];
            var row = 0;
            for (var i = startIdx; i < _indices.size() && row < 3; i++) {
                var selected = (i == _selectedIdx);
                var ev = events[_indices[i]];
                var text = formatRow(ev);

                if (selected) {
                    var boxW = (width * 0.88).toNumber();
                    var boxH = (height * 0.105).toNumber();
                    var boxX = centerX - (boxW / 2);
                    var boxY = (height * yCenters[row] - (boxH / 2)).toNumber();

                    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_WHITE);
                    dc.fillRoundedRectangle(boxX, boxY, boxW, boxH, 8);

                    dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
                    dc.drawText(
                        centerX,
                        height * yCenters[row],
                        Graphics.FONT_XTINY,
                        text,
                        Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
                    );
                } else {
                    dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
                    dc.drawText(
                        centerX,
                        height * yCenters[row],
                        Graphics.FONT_XTINY,
                        text,
                        Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
                    );
                }
                row++;
            }
        }

        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        if (_confirm) {
            dc.drawText(centerX, height * 0.76, Graphics.FONT_XTINY, "SEL: POTWIERDZ", Graphics.TEXT_JUSTIFY_CENTER);
            dc.drawText(centerX, height * 0.85, Graphics.FONT_XTINY, "BACK: ANULUJ", Graphics.TEXT_JUSTIFY_CENTER);
        } else {
            dc.drawText(centerX, height * 0.76, Graphics.FONT_XTINY, "UP/DN: WYBIERZ", Graphics.TEXT_JUSTIFY_CENTER);
            dc.drawText(centerX, height * 0.85, Graphics.FONT_XTINY, "SEL: USUN", Graphics.TEXT_JUSTIFY_CENTER);
        }
    }
}

class LiveEventDeleteDelegate extends WatchUi.BehaviorDelegate {

    private var _view as LiveEventDeleteView;

    function initialize(view as LiveEventDeleteView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onPreviousPage() as Boolean {
        _view.move(-1);
        return true;
    }

    function onNextPage() as Boolean {
        _view.move(1);
        return true;
    }

    function onSelect() as Boolean {
        if (_view.confirmOrDelete()) {
            WatchUi.popView(WatchUi.SLIDE_DOWN);
        }
        return true;
    }

    function onBack() as Boolean {
        if (_view.isConfirming()) {
            _view.cancelConfirm();
            return true;
        }
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        return true;
    }
}
