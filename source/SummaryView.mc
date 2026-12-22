import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class SummaryView extends WatchUi.View {

    private var _firstHalfSec as Number;
    private var _secondHalfSec as Number;
    private var _breakSec as Number;
    private var _isTestMode as Boolean;
    private var _events as Array<MatchEvent>;

    function initialize(
        firstHalfSec as Number,
        secondHalfSec as Number,
        breakSec as Number,
        isTestMode as Boolean,
        events as Array<MatchEvent>
    ) {
        View.initialize();
        _firstHalfSec = firstHalfSec;
        _secondHalfSec = secondHalfSec;
        _breakSec = breakSec;
        _isTestMode = isTestMode;
        _events = events;
    }

    private function formatDuration(totalSec as Number) as String {
        var mins = totalSec / 60;
        var secs = totalSec % 60;
        return Lang.format("$1$:$2$", [mins.format("%02d"), secs.format("%02d")]);
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var width = dc.getWidth();
        var height = dc.getHeight();
        var centerX = width / 2;

        var homeGoals = 0; var awayGoals = 0;
        var homeYellow = 0; var awayYellow = 0;
        var homeRed = 0; var awayRed = 0;

        for (var i = 0; i < _events.size(); i++) {
            var ev = _events[i];
            if (ev.team == MatchEvents.TEAM_HOME) {
                if (ev.type == MatchEvents.EVENT_GOAL) { homeGoals++; }
                else if (ev.type == MatchEvents.EVENT_YELLOW) { homeYellow++; }
                else if (ev.type == MatchEvents.EVENT_RED) { homeRed++; }
            } else {
                if (ev.type == MatchEvents.EVENT_GOAL) { awayGoals++; }
                else if (ev.type == MatchEvents.EVENT_YELLOW) { awayYellow++; }
                else if (ev.type == MatchEvents.EVENT_RED) { awayRed++; }
            }
        }

        var totalMatchSec = _firstHalfSec + _secondHalfSec;
        var title = _isTestMode ? "TEST: PODSUMOWANIE" : "PODSUMOWANIE";

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, height * 0.12, Graphics.FONT_SMALL, title, Graphics.TEXT_JUSTIFY_CENTER);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, height * 0.25, Graphics.FONT_MEDIUM, homeGoals.format("%d") + " : " + awayGoals.format("%d"), Graphics.TEXT_JUSTIFY_CENTER);

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, height * 0.41, Graphics.FONT_XTINY, "Mecz: " + formatDuration(totalMatchSec) + " | P: " + formatDuration(_breakSec), Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(centerX, height * 0.50, Graphics.FONT_XTINY, "1P: " + formatDuration(_firstHalfSec) + " | 2P: " + formatDuration(_secondHalfSec), Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(centerX, height * 0.60, Graphics.FONT_XTINY, "Z: " + homeYellow.format("%d") + "-" + awayYellow.format("%d") + "  C: " + homeRed.format("%d") + "-" + awayRed.format("%d"), Graphics.TEXT_JUSTIFY_CENTER);

        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, height * 0.74, Graphics.FONT_XTINY, "SEL: LISTA (" + _events.size().format("%d") + ")", Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(centerX, height * 0.83, Graphics.FONT_XTINY, "BACK: NOWY MECZ", Graphics.TEXT_JUSTIFY_CENTER);
    }
}

class SummaryDelegate extends WatchUi.BehaviorDelegate {

    private var _onClose as Method?;
    private var _events as Array<MatchEvent>;

    function initialize(onClose as Method?, events as Array<MatchEvent>) {
        BehaviorDelegate.initialize();
        _onClose = onClose;
        _events = events;
    }

    function onBack() as Boolean {
        if (_onClose != null) {
            _onClose.invoke();
        }
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        return true;
    }

    function onSelect() as Boolean {
        var evView = new SummaryEventsView(_events);
        WatchUi.pushView(evView, new SummaryEventsDelegate(evView), WatchUi.SLIDE_UP);
        return true;
    }
}
