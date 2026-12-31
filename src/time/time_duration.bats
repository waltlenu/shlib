check_duration() {
    local input="$1" format="$2" expected="$3" output
    if [[ -n "$format" ]]; then
        output=$(shlib::time_duration "$input" "$format")
    else
        output=$(shlib::time_duration "$input")
    fi
    if [[ "$output" != "$expected" ]]; then
        printf 'time_duration %s %s: expected %q, got %q\n' "$input" "${format:-short}" "$expected" "$output" >&2
        return 1
    fi
}

@test "shlib::time_duration short format (default)" {
    check_duration 90061 "" "1d 1h 1m 1s"
    check_duration 86460 "" "1d 1m"
    check_duration 86401 "" "1d 1s"
    check_duration 3661 "" "1h 1m 1s"
    check_duration 90 "" "1m 30s"
    check_duration 45 "" "45s"
    check_duration 86400 "" "1d"
    check_duration 3600 "" "1h"
    check_duration 60 "" "1m"
    check_duration 1 "" "1s"
    check_duration 3601 "" "1h 1s"
    check_duration 694861 "" "8d 1h 1m 1s"
    check_duration 63072000 "" "730d"
    check_duration 31536000 "" "365d"
    check_duration -90 "" "-1m 30s"
    check_duration 0 "" "0s"
    # Unknown format defaults to short
    check_duration 90 unknown "1m 30s"
}

@test "shlib::time_duration compact format" {
    check_duration 90061 compact "1d1h1m1s"
    check_duration -90 compact "-1m30s"
    check_duration 0 compact "0s"
    check_duration 3600 compact "1h"
}

@test "shlib::time_duration long format" {
    check_duration 172800 long "2 days"
    check_duration 90061 long "1 day, 1 hour, 1 minute, 1 second"
    check_duration 180122 long "2 days, 2 hours, 2 minutes, 2 seconds"
    check_duration 3601 long "1 hour, 1 second"
    check_duration 120 long "2 minutes"
    check_duration 3600 long "1 hour"
    check_duration 1 long "1 second"
    check_duration -90 long "-1 minute, 30 seconds"
    check_duration 0 long "0 seconds"
}

@test "shlib::time_duration long format does not abort strict-mode caller" {
    run bash -c "source '${PROJECT_DIR}/../shlib.bash'; shlib::time_duration 90061 long; echo reached"
    [[ "$status" -eq 0 ]]
    [[ "$output" == *"1 day, 1 hour, 1 minute, 1 second"* ]]
    [[ "$output" == *"reached"* ]]
}
