import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class SummaryEventsView extends WatchUi.View {

    private var _events as Array<MatchEvent>;
    private var _scrollIdx = 0;

    function initialize(events as Array<MatchEvent>) {
        View.initialize();
        _events = events;
    }

    function scroll(delta as Number) as Void {
        if (_events.size() == 0) { return; }
        _scrollIdx += delta;
        if (_scrollIdx < 0) { _scrollIdx = 0; }
        if (_scrollIdx >= _events.size()) { _scrollIdx = _events.size() - 1; }
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var width = dc.getWidth();
        var height = dc.getHeight();
        var centerX = width / 2;

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, height * 0.14, Graphics.FONT_SMALL, "ZDARZENIA", Graphics.TEXT_JUSTIFY_CENTER);

        if (_events.size() == 0) {
            dc.drawText(centerX, height * 0.48, Graphics.FONT_XTINY, "Brak wpisow", Graphics.TEXT_JUSTIFY_CENTER);
        } else {
            var yPositions = [0.32, 0.46, 0.60];
            for (var i = 0; i < 3; i++) {
                var idx = _scrollIdx + i;
                if (idx >= _events.size()) { break; }
                var line = MatchEvents.describeEvent(_events[idx]);
                dc.drawText(centerX, height * yPositions[i], Graphics.FONT_XTINY, line, Graphics.TEXT_JUSTIFY_CENTER);
            }
        }

        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, height * 0.76, Graphics.FONT_XTINY, "UP/DN: PRZEWIN", Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(centerX, height * 0.85, Graphics.FONT_XTINY, "BACK: WROC", Graphics.TEXT_JUSTIFY_CENTER);
    }
}

class SummaryEventsDelegate extends WatchUi.BehaviorDelegate {
    private var _view as SummaryEventsView;

    function initialize(view as SummaryEventsView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onNextPage() as Boolean {
        _view.scroll(1);
        return true;
    }

    function onPreviousPage() as Boolean {
        _view.scroll(-1);
        return true;
    }

    function onBack() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        return true;
    }
}
