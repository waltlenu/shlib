# All tests pin TZ=UTC: shlib::time_fromunix formats in local time, so
# without pinning the expected values depend on the tester's timezone.

@test "shlib::time_fromunix formats timestamp as date" {
    export TZ=UTC
    run shlib::time_fromunix 1704067200 "%Y-%m-%d"
    [[ "$status" -eq 0 ]]
    [[ "$output" == "2024-01-01" ]]
}

@test "shlib::time_fromunix handles epoch zero" {
    export TZ=UTC
    run shlib::time_fromunix 0 "%Y"
    [[ "$status" -eq 0 ]]
    [[ "$output" == "1970" ]]
}

@test "shlib::time_fromunix handles full datetime format" {
    export TZ=UTC
    run shlib::time_fromunix 1704067200 "%Y-%m-%d %H:%M:%S"
    [[ "$status" -eq 0 ]]
    [[ "$output" == "2024-01-01 00:00:00" ]]
}

@test "shlib::time_fromunix handles hour format" {
    export TZ=UTC
    run shlib::time_fromunix 1704067200 "%H"
    [[ "$status" -eq 0 ]]
    [[ "$output" == "00" ]]
}

@test "shlib::time_fromunix handles month name format" {
    export TZ=UTC
    run shlib::time_fromunix 1704067200 "%B"
    [[ "$status" -eq 0 ]]
    [[ "$output" == "January" ]]
}

@test "shlib::time_fromunix handles negative timestamp" {
    export TZ=UTC
    run shlib::time_fromunix -86400 "%Y"
    [[ "$status" -eq 0 ]]
    [[ "$output" == "1969" ]]
}

@test "shlib::time_fromunix handles weekday format" {
    export TZ=UTC
    run shlib::time_fromunix 1704067200 "%A"
    [[ "$status" -eq 0 ]]
    [[ "$output" == "Monday" ]]
}

@test "shlib::time_fromunix returns error for invalid timestamp" {
    bats_require_minimum_version "1.5.0"
    run ! shlib::time_fromunix "invalid" "%Y-%m-%d"
}

@test "shlib::time_fromunix with very large future timestamp" {
    export TZ=UTC
    # Year 2100: 4102444800
    run shlib::time_fromunix 4102444800 "%Y"
    [[ "$status" -eq 0 ]]
    [[ "$output" == "2100" ]]
}

@test "shlib::time_fromunix ignores file with timestamp-like name in cwd" {
    export TZ=UTC
    local tmpdir
    tmpdir=$(mktemp -d)
    touch "$tmpdir/1704067200"
    pushd "$tmpdir" >/dev/null
    run shlib::time_fromunix 1704067200 "%Y-%m-%d"
    popd >/dev/null
    [[ "$status" -eq 0 ]]
    [[ "$output" == "2024-01-01" ]]
    rm -rf "$tmpdir"
}
