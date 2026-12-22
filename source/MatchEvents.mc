import Toybox.Lang;

module MatchEvents {
    enum {
        TEAM_HOME,
        TEAM_AWAY
    }

    enum {
        EVENT_GOAL,
        EVENT_YELLOW,
        EVENT_RED
    }

    const YELLOW_REASONS = [
        "Niesportowe",
        "Faul taktyczny",
        "Krytyka sedz.",
        "Opoznianie gry",
        "Odleglosc"
    ];

    const RED_REASONS = [
        "2x zolta",
        "Powazny faul",
        "Niesportowe",
        "DOGSO (faul)",
        "DOGSO (reka)",
        "Obrazliwy jez."
    ];

    function formatMinute(ev as MatchEvent) as String {
        if (ev.addedMinute > 0) {
            return ev.minute.format("%d") + "+" + ev.addedMinute.format("%d") + "'";
        }
        return ev.minute.format("%d") + "'";
    }

    function describeEvent(ev as MatchEvent) as String {
        var teamStr = (ev.team == TEAM_HOME) ? "GOSP" : "GOSC";
        var typeStr = "GOL";
        if (ev.type == EVENT_YELLOW) { typeStr = "ZOLTA"; }
        else if (ev.type == EVENT_RED) { typeStr = "CZERWONA"; }

        var desc = formatMinute(ev) + " " + teamStr + " #" + ev.playerNumber.format("%d") + " " + typeStr;

        if (ev.type == EVENT_YELLOW && ev.reasonIdx >= 0 && ev.reasonIdx < YELLOW_REASONS.size()) {
            desc += " (" + YELLOW_REASONS[ev.reasonIdx] + ")";
        } else if (ev.type == EVENT_RED && ev.reasonIdx >= 0 && ev.reasonIdx < RED_REASONS.size()) {
            desc += " (" + RED_REASONS[ev.reasonIdx] + ")";
        }
        return desc;
    }
}

class MatchEvent {
    public var minute as Number;
    public var addedMinute as Number;
    public var team as Number;
    public var type as Number;
    public var reasonIdx as Number;
    public var playerNumber as Number;

    function initialize(
        minute as Number,
        addedMinute as Number,
        team as Number,
        type as Number,
        reasonIdx as Number,
        playerNumber as Number
    ) {
        self.minute = minute;
        self.addedMinute = addedMinute;
        self.team = team;
        self.type = type;
        self.reasonIdx = reasonIdx;
        self.playerNumber = playerNumber;
    }
}
