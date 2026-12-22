import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class MatchHistoryView extends WatchUi.View {

    private var _matches as Array<Dictionary> = [];
    private var _idx = 0;

    function initialize() {
        View.initialize();
        _matches = MatchHistory.loadMatches();
    }

    function getSelectedEvents() as Array<MatchEvent> {
        if (_matches.size() == 0) { return []; }
        return MatchHistory.extractEvents(_matches[_idx]);
    }

    function move(delta as Number) as Void {
        if (_matches.size() == 0) { return; }
        var count = _matches.size();
        _idx = (_idx + delta) % count;
        if (_idx < 0) { _idx += count; }
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var width = dc.getWidth();
        var height = dc.getHeight();
        var centerX = width / 2;

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, height * 0.12, Graphics.FONT_SMALL, "OSTATNIE MECZE", Graphics.TEXT_JUSTIFY_CENTER);

        if (_matches.size() == 0) {
            dc.drawText(centerX, height * 0.48, Graphics.FONT_XTINY, "Brak zapisanych meczow", Graphics.TEXT_JUSTIFY_CENTER);
        } else {
            var entry = _matches[_idx];
            var hg = (entry.get("hg") != null) ? (entry.get("hg") as Number) : 0;
            var ag = (entry.get("ag") != null) ? (entry.get("ag") as Number) : 0;
            var events = MatchHistory.extractEvents(entry);

            dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
            dc.drawText(
                centerX,
                height * 0.22,
                Graphics.FONT_XTINY,
                "Mecz " + (_idx + 1).format("%d") + "/" + _matches.size().format("%d"),
                Graphics.TEXT_JUSTIFY_CENTER
            );

            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            dc.drawText(
                centerX,
                height * 0.33,
                Graphics.FONT_MEDIUM,
                hg.format("%d") + " : " + ag.format("%d"),
                Graphics.TEXT_JUSTIFY_CENTER
            );

            dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
            if (events.size() == 0) {
                dc.drawText(centerX, height * 0.54, Graphics.FONT_XTINY, "Brak zdarzen", Graphics.TEXT_JUSTIFY_CENTER);
            } else {
                var yPos = [0.47, 0.55, 0.63];
                var shown = (events.size() > 3) ? 3 : events.size();
                for (var i = 0; i < shown; i++) {
                    dc.drawText(
                        centerX,
                        height * yPos[i],
                        Graphics.FONT_XTINY,
                        MatchEvents.describeEvent(events[i]),
                        Graphics.TEXT_JUSTIFY_CENTER
                    );
                }
            }
        }

        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, height * 0.75, Graphics.FONT_XTINY, "UP/DN: MECZ | SEL: LISTA", Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(centerX, height * 0.84, Graphics.FONT_XTINY, "BACK: WYBOR CZASU", Graphics.TEXT_JUSTIFY_CENTER);
    }
}

class MatchHistoryDelegate extends WatchUi.BehaviorDelegate {

    private var _view as MatchHistoryView;

    function initialize(view as MatchHistoryView) {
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
        var evs = _view.getSelectedEvents();
        var evView = new SummaryEventsView(evs);
        WatchUi.pushView(evView, new SummaryEventsDelegate(evView), WatchUi.SLIDE_UP);
        return true;
    }

    function onBack() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        return true;
    }
}
