import Toybox.Application.Storage;
import Toybox.Lang;

module MatchHistory {
    const STORAGE_KEY = "ref_last_matches_v1";
    const MAX_MATCHES = 3;

    function saveMatch(
        firstHalfSec as Number,
        secondHalfSec as Number,
        breakSec as Number,
        isTestMode as Boolean,
        events as Array<MatchEvent>
    ) as Void {
        var homeGoals = 0;
        var awayGoals = 0;
        var serializedEvents = [] as Array<Dictionary>;

        for (var i = 0; i < events.size(); i++) {
            var ev = events[i];
            if (ev.type == MatchEvents.EVENT_GOAL) {
                if (ev.team == MatchEvents.TEAM_HOME) { homeGoals++; }
                else { awayGoals++; }
            }
            serializedEvents.add({
                "m" => ev.minute,
                "a" => ev.addedMinute,
                "t" => ev.team,
                "k" => ev.type,
                "r" => ev.reasonIdx,
                "p" => ev.playerNumber
            });
        }

        var entry = {
            "hg" => homeGoals,
            "ag" => awayGoals,
            "dur" => firstHalfSec + secondHalfSec,
            "brk" => breakSec,
            "test" => isTestMode,
            "ev" => serializedEvents
        };

        var existing = Storage.getValue(STORAGE_KEY);
        var list = [] as Array<Dictionary>;
        if (existing != null && existing instanceof Lang.Array) {
            for (var i = 0; i < existing.size(); i++) {
                if (existing[i] instanceof Lang.Dictionary) {
                    list.add(existing[i] as Dictionary);
                }
            }
        }

        // Najnowszy na początku
        var updated = [entry] as Array<Dictionary>;
        for (var i = 0; i < list.size() && updated.size() < MAX_MATCHES; i++) {
            updated.add(list[i]);
        }

        Storage.setValue(STORAGE_KEY, updated);
    }

    function loadMatches() as Array<Dictionary> {
        var raw = Storage.getValue(STORAGE_KEY);
        var result = [] as Array<Dictionary>;
        if (raw != null && raw instanceof Lang.Array) {
            for (var i = 0; i < raw.size() && i < MAX_MATCHES; i++) {
                if (raw[i] instanceof Lang.Dictionary) {
                    result.add(raw[i] as Dictionary);
                }
            }
        }
        return result;
    }

    function extractEvents(entry as Dictionary) as Array<MatchEvent> {
        var out = [] as Array<MatchEvent>;
        var rawEvents = entry.get("ev");
        if (rawEvents == null || !(rawEvents instanceof Lang.Array)) {
            return out;
        }

        for (var i = 0; i < rawEvents.size(); i++) {
            var item = rawEvents[i];
            if (item instanceof Lang.Dictionary) {
                var d = item as Dictionary;
                var m = (d.get("m") != null) ? (d.get("m") as Number) : 1;
                var a = (d.get("a") != null) ? (d.get("a") as Number) : 0;
                var t = (d.get("t") != null) ? (d.get("t") as Number) : MatchEvents.TEAM_HOME;
                var k = (d.get("k") != null) ? (d.get("k") as Number) : MatchEvents.EVENT_GOAL;
                var r = (d.get("r") != null) ? (d.get("r") as Number) : -1;
                var p = (d.get("p") != null) ? (d.get("p") as Number) : 1;
                out.add(new MatchEvent(m, a, t, k, r, p));
            }
        }
        return out;
    }
}
