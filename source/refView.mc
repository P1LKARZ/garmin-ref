import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class RefView extends WatchUi.View {

    private var _controller as MatchController;

    function initialize(controller as MatchController) {
        View.initialize();
        _controller = controller;
    }

    function onShow() as Void {
        _controller.tryShowHistoryOnSelectHalf();
    }

    private function drawHints(
        dc as Dc,
        centerX as Number,
        height as Number,
        line1 as String,
        line2 as String
    ) as Void {
        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        if (line1.length() > 0) {
            dc.drawText(centerX, height * 0.74, Graphics.FONT_XTINY, line1, Graphics.TEXT_JUSTIFY_CENTER);
        }
        if (line2.length() > 0) {
            dc.drawText(centerX, height * 0.83, Graphics.FONT_XTINY, line2, Graphics.TEXT_JUSTIFY_CENTER);
        }
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var width = dc.getWidth();
        var height = dc.getHeight();
        var centerX = width / 2;

        if (_controller.hasSecondYellowAlert()) {
            dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
            dc.drawText(centerX, height * 0.24, Graphics.FONT_SMALL, "DRUGA ZOLTA", Graphics.TEXT_JUSTIFY_CENTER);

            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            dc.drawText(
                centerX,
                height * 0.48,
                Graphics.FONT_MEDIUM,
                _controller.getSecondYellowText(),
                Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
            );

            drawHints(dc, centerX, height, "SEL: OK", "BACK: OK");
            return;
        }

        var state = _controller.getState();
        var isTest = _controller.isTestMode();
        var running = _controller.isRunning();

        if (state == STATE_SELECT_HALF) {
            dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
            dc.drawText(centerX, height * 0.20, Graphics.FONT_SMALL, "DLUGOSC POLOWY", Graphics.TEXT_JUSTIFY_CENTER);

            var presetStr = isTest
                ? "TEST 5s"
                : Lang.format("$1$ min", [_controller.getHalfDurationSec() / 60]);

            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            dc.drawText(centerX, height * 0.46, Graphics.FONT_NUMBER_HOT, presetStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

            drawHints(dc, centerX, height, "UP/DN: ZMIEN", "SEL: OK");
            return;
        }

        if (state == STATE_HALF_TIME) {
            var htLabel = running ? "PRZERWA" : "PRZERWA (PAUZA)";
            if (isTest) {
                htLabel = "TEST: " + htLabel;
            }
            dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
            dc.drawText(centerX, height * 0.22, Graphics.FONT_SMALL, htLabel, Graphics.TEXT_JUSTIFY_CENTER);

            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            dc.drawText(centerX, height * 0.45, Graphics.FONT_NUMBER_HOT, MatchHelpers.formatDuration(_controller.getHalftimeRemainingSec()), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

            var htLine1 = running ? "SEL: PAUZA" : "SEL: WZNOW";
            drawHints(dc, centerX, height, htLine1, "BACK: 2P");
            return;
        }

        var label = "";
        if (state == STATE_PRE_MATCH || state == STATE_FIRST_HALF) {
            label = "1. POLOWA";
        } else if (state == STATE_PRE_SECOND_HALF || state == STATE_SECOND_HALF) {
            label = "2. POLOWA";
        } else if (state == STATE_FULL_TIME) {
            label = "KONIEC";
        }

        if ((state == STATE_FIRST_HALF || state == STATE_SECOND_HALF) && !running) {
            label = label + " (PAUZA)";
        }

        if (isTest) {
            label = (label.length() > 0) ? ("TEST: " + label) : "TEST";
        }

        if (label.length() > 0) {
            dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
            dc.drawText(centerX, height * 0.22, Graphics.FONT_SMALL, label, Graphics.TEXT_JUSTIFY_CENTER);
        }

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, height * 0.45, Graphics.FONT_NUMBER_HOT, MatchHelpers.formatDuration(_controller.getElapsedSec()), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        var line1 = "SELECT: START";
        var line2 = "";
        if (state == STATE_PRE_MATCH) {
            line1 = "SELECT: START";
            line2 = "BACK: ZMIANA";
        } else if (state == STATE_FIRST_HALF || state == STATE_SECOND_HALF) {
            line1 = running ? "SEL: PAUZA" : "SEL: WZNOW";
            line2 = "BACK: KONIEC";
        } else if (state == STATE_PRE_SECOND_HALF) {
            line1 = "SELECT: START";
        }
        drawHints(dc, centerX, height, line1, line2);
    }
}
