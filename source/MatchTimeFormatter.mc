import Toybox.Attention;
import Toybox.Lang;

module MatchHelpers {
    function formatDuration(totalSec as Number) as String {
        var mins = totalSec / 60;
        var secs = totalSec % 60;
        return Lang.format("$1$:$2$", [mins.format("%02d"), secs.format("%02d")]);
    }

    function vibrateHalfEnd() as Void {
        if (Attention has :vibrate) {
            var vibeData = [
                new Attention.VibeProfile(100, 1000),
                new Attention.VibeProfile(0, 300),
                new Attention.VibeProfile(100, 1000)
            ];
            Attention.vibrate(vibeData);
        }
    }

    function vibrateAddedMinute() as Void {
        if (Attention has :vibrate) {
            var vibeData = [
                new Attention.VibeProfile(70, 350)
            ];
            Attention.vibrate(vibeData);
        }
    }
}
