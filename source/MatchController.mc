import Toybox.Attention;
import Toybox.Lang;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

class MatchController {

    private var _presetIdx = 0;
    private var _halfDurationSec = 45 * 60;
    private var _isTestMode = false;

    private var _state = STATE_SELECT_HALF;
    private var _elapsedSec = 0;
    private var _halftimeRemainingSec = 0;

    private var _firstHalfElapsedSec = 0;
    private var _breakElapsedSec = 0;
    private var _secondHalfElapsedSec = 0;

    private var _isRunning = false;
    private var _halfAlertTriggered = false;
    private var _addedElapsedSec = 0;
    private var _timer as Timer.Timer?;

    private var _events as Array<MatchEvent> = [];
    private var _secondYellowAlert as Boolean = false;
    private var _secondYellowText as String = "";
    private var _historyPromptShown as Boolean = false;

    function initialize() {
        _timer = new Timer.Timer();
        applyPreset(MatchConfig.HALF_PRESETS.size() - 1);
    }

    function getState() as Number { return _state; }
    function getHalfDurationSec() as Number { return _halfDurationSec; }
    function isTestMode() as Boolean { return _isTestMode; }
    function isRunning() as Boolean { return _isRunning; }
    function getElapsedSec() as Number { return _elapsedSec; }
    function getHalftimeRemainingSec() as Number { return _halftimeRemainingSec; }
    function getEvents() as Array<MatchEvent> { return _events; }

    function hasSecondYellowAlert() as Boolean { return _secondYellowAlert; }
    function getSecondYellowText() as String { return _secondYellowText; }

    function clearSecondYellowAlert() as Void {
        _secondYellowAlert = false;
        _secondYellowText = "";
        WatchUi.requestUpdate();
    }

    function tryShowHistoryOnSelectHalf() as Void {
        if (_state != STATE_SELECT_HALF || _historyPromptShown) {
            return;
        }
        if (MatchHistory.loadMatches().size() == 0) {
            return;
        }
        _historyPromptShown = true;
        var histView = new MatchHistoryView();
        WatchUi.pushView(histView, new MatchHistoryDelegate(histView), WatchUi.SLIDE_UP);
    }

    function getTargetSec() as Number {
        if (_state == STATE_SECOND_HALF && MatchConfig.SECOND_HALF_CONTINUOUS) {
            return _halfDurationSec * 2;
        }
        return _halfDurationSec;
    }

    function isAddedTime() as Boolean {
        return (_state == STATE_FIRST_HALF || _state == STATE_SECOND_HALF)
            && (_elapsedSec >= getTargetSec());
    }

    private function applyPreset(idx as Number) as Void {
        _presetIdx = idx;
        _halfDurationSec = MatchConfig.HALF_PRESETS[_presetIdx];
        _isTestMode = (_halfDurationSec == 5);
    }

    private function getHalftimeDurationSec() as Number {
        return _isTestMode ? MatchConfig.TEST_HALFTIME_DURATION_SEC : MatchConfig.HALFTIME_DURATION_SEC;
    }

    function cycleHalfDuration(delta as Number) as Void {
        if (_state != STATE_SELECT_HALF) { return; }

        var count = MatchConfig.HALF_PRESETS.size();
        var nextIdx = (_presetIdx + delta) % count;
        if (nextIdx < 0) { nextIdx += count; }
        applyPreset(nextIdx);
        WatchUi.requestUpdate();
    }

    function onTick() as Void {
        if (!_isRunning) { return; }

        if (_state == STATE_HALF_TIME) {
            _breakElapsedSec++;
            if (_halftimeRemainingSec > 0) {
                _halftimeRemainingSec--;
                if (_halftimeRemainingSec == 0) {
                    stopTimer();
                    MatchHelpers.vibrateHalfEnd();
                    prepareSecondHalf();
                }
            }
            WatchUi.requestUpdate();
            return;
        }

        _elapsedSec++;
        if (_state == STATE_FIRST_HALF) {
            _firstHalfElapsedSec++;
        } else if (_state == STATE_SECOND_HALF) {
            _secondHalfElapsedSec++;
        }

        var targetSec = getTargetSec();
        if (_elapsedSec >= targetSec) {
            if (!_halfAlertTriggered) {
                _halfAlertTriggered = true;
                _addedElapsedSec = 0;
                MatchHelpers.vibrateHalfEnd();
            } else {
                _addedElapsedSec++;
                var interval = _isTestMode
                    ? MatchConfig.TEST_ADDED_VIBRATION_INTERVAL_SEC
                    : MatchConfig.ADDED_VIBRATION_INTERVAL_SEC;
                if (_addedElapsedSec % interval == 0) {
                    MatchHelpers.vibrateAddedMinute();
                }
            }
        }

        WatchUi.requestUpdate();
    }

    function toggleStartPause() as Void {
        if (_state == STATE_SELECT_HALF) {
            _state = STATE_PRE_MATCH;
            resetMatchStats();
        } else if (_state == STATE_PRE_MATCH) {
            _state = STATE_FIRST_HALF;
            resetCounters();
            startTimer();
        } else if (_state == STATE_HALF_TIME) {
            if (_isRunning) { stopTimer(); } else { startTimer(); }
        } else if (_state == STATE_PRE_SECOND_HALF) {
            _state = STATE_SECOND_HALF;
            resetCounters();
            startTimer();
        } else if (_state == STATE_FIRST_HALF || _state == STATE_SECOND_HALF) {
            if (_isRunning) { stopTimer(); } else { startTimer(); }
        }
        WatchUi.requestUpdate();
    }

    function handleBackAction() as Boolean {
        if (_state == STATE_SELECT_HALF) {
            return false;
        } else if (_state == STATE_PRE_MATCH) {
            _state = STATE_SELECT_HALF;
        } else if (_state == STATE_FIRST_HALF) {
            enterHalfTimeAuto();
        } else if (_state == STATE_HALF_TIME) {
            prepareSecondHalf();
        } else if (_state == STATE_PRE_SECOND_HALF) {
            _state = STATE_HALF_TIME;
            _halftimeRemainingSec = getHalftimeDurationSec();
            startTimer();
        } else if (_state == STATE_SECOND_HALF) {
            finishMatch();
        } else if (_state == STATE_FULL_TIME) {
            resetToSelectHalf();
        }
        WatchUi.requestUpdate();
        return true;
    }

    function removeEventAt(idx as Number) as Boolean {
        if (idx < 0 || idx >= _events.size()) {
            return false;
        }
        var ev = _events[idx];
        System.println("[EVENT DEL] " + MatchEvents.describeEvent(ev));
        _events.remove(ev);
        WatchUi.requestUpdate();
        return true;
    }

    function openEventWizard() as Boolean {
        if (_state == STATE_FIRST_HALF || _state == STATE_SECOND_HALF || _state == STATE_HALF_TIME) {
            var wizView = new EventWizardView(self);
            WatchUi.pushView(wizView, new EventWizardDelegate(wizView), WatchUi.SLIDE_UP);
            return true;
        }
        return false;
    }

    function recordEvent(team as Number, type as Number, reasonIdx as Number, playerNumber as Number) as Void {
        var targetSec = getTargetSec();
        var min = (_elapsedSec / 60) + 1;
        var added = 0;

        if (_elapsedSec >= targetSec) {
            min = targetSec / 60;
            added = ((_elapsedSec - targetSec) / 60) + 1;
        }

        var ev = new MatchEvent(min, added, team, type, reasonIdx, playerNumber);
        _events.add(ev);

        System.println("[EVENT] " + MatchEvents.describeEvent(ev));

        if (type == MatchEvents.EVENT_YELLOW) {
            var yellowCount = 0;
            for (var i = 0; i < _events.size(); i++) {
                var item = _events[i];
                if (item.type == MatchEvents.EVENT_YELLOW && item.team == team && item.playerNumber == playerNumber) {
                    yellowCount++;
                }
            }

            if (yellowCount == 2) {
                var secondYellowReasonIdx = 0;
                for (var r = 0; r < MatchEvents.RED_REASONS.size(); r++) {
                    if (MatchEvents.RED_REASONS[r].equals("2x zolta")) {
                        secondYellowReasonIdx = r;
                        break;
                    }
                }

                var redEv = new MatchEvent(
                    min,
                    added,
                    team,
                    MatchEvents.EVENT_RED,
                    secondYellowReasonIdx,
                    playerNumber
                );
                _events.add(redEv);
                System.println("[EVENT AUTO] " + MatchEvents.describeEvent(redEv));

                triggerSecondYellowAlert(team, playerNumber);
            }
        }

        WatchUi.requestUpdate();
    }

    private function triggerSecondYellowAlert(team as Number, playerNumber as Number) as Void {
        var teamStr = (team == MatchEvents.TEAM_HOME) ? "GOSP" : "GOSC";
        _secondYellowText = teamStr + " #" + playerNumber.format("%d");
        _secondYellowAlert = true;

        System.println("[ALERT] DRUGA ZOLTA: " + _secondYellowText);

        if (Attention has :vibrate) {
            var vibeProfile = [
                new Attention.VibeProfile(100, 220),
                new Attention.VibeProfile(0, 140),
                new Attention.VibeProfile(100, 220),
                new Attention.VibeProfile(0, 140),
                new Attention.VibeProfile(100, 220)
            ];
            Attention.vibrate(vibeProfile);
        }
    }

    private function enterHalfTimeAuto() as Void {
        stopTimer();
        _state = STATE_HALF_TIME;
        _halftimeRemainingSec = getHalftimeDurationSec();
        resetCounters();
        startTimer();

        if (_events.size() > 0) {
            var evView = new SummaryEventsView(_events);
            WatchUi.pushView(evView, new SummaryEventsDelegate(evView), WatchUi.SLIDE_UP);
        }
    }

    private function prepareSecondHalf() as Void {
        stopTimer();
        _state = STATE_PRE_SECOND_HALF;
        _elapsedSec = MatchConfig.SECOND_HALF_CONTINUOUS ? _halfDurationSec : 0;
        _halftimeRemainingSec = 0;
        resetCounters();
    }

    private function finishMatch() as Void {
        stopTimer();
        _state = STATE_FULL_TIME;
        WatchUi.requestUpdate();

        MatchHistory.saveMatch(
            _firstHalfElapsedSec,
            _secondHalfElapsedSec,
            _breakElapsedSec,
            _isTestMode,
            _events
        );

        var summaryView = new SummaryView(
            _firstHalfElapsedSec,
            _secondHalfElapsedSec,
            _breakElapsedSec,
            _isTestMode,
            _events
        );
        var summaryDelegate = new SummaryDelegate(method(:resetToSelectHalf), _events);
        WatchUi.pushView(summaryView, summaryDelegate, WatchUi.SLIDE_UP);
    }

    function resetToSelectHalf() as Void {
        _state = STATE_SELECT_HALF;
        resetMatchStats();
        WatchUi.requestUpdate();
    }

    private function resetMatchStats() as Void {
        _elapsedSec = 0;
        _halftimeRemainingSec = 0;
        _firstHalfElapsedSec = 0;
        _breakElapsedSec = 0;
        _secondHalfElapsedSec = 0;
        _events = [];
        _secondYellowAlert = false;
        _secondYellowText = "";
        resetCounters();
    }

    private function resetCounters() as Void {
        _halfAlertTriggered = false;
        _addedElapsedSec = 0;
    }

    private function startTimer() as Void {
        _isRunning = true;
        if (_timer != null) {
            _timer.start(method(:onTick), 1000, true);
        }
    }

    private function stopTimer() as Void {
        _isRunning = false;
        if (_timer != null) {
            _timer.stop();
        }
    }
}
