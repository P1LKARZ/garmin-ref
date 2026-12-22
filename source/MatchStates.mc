enum {
    STATE_SELECT_HALF,
    STATE_PRE_MATCH,
    STATE_FIRST_HALF,
    STATE_HALF_TIME,
    STATE_PRE_SECOND_HALF,
    STATE_SECOND_HALF,
    STATE_FULL_TIME
}

module MatchConfig {
    const HALF_PRESETS = [
        45 * 60,
        40 * 60,
        35 * 60,
        30 * 60,
        25 * 60,
        20 * 60,
        15 * 60,
        10 * 60,
        5
    ];

    const HALFTIME_DURATION_SEC = 15 * 60;
    const TEST_HALFTIME_DURATION_SEC = 5;

    const ADDED_VIBRATION_INTERVAL_SEC = 60;
    const TEST_ADDED_VIBRATION_INTERVAL_SEC = 5;

    const SECOND_HALF_CONTINUOUS = true;
}
