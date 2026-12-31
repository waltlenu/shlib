@test "shlib::time_elapsed returns elapsed time short format" {
    local start
    start=$(shlib::time_now)
    run shlib::time_elapsed "$start"
    [[ "$status" -eq 0 ]]
    [[ "$output" =~ ^[0-9]+s$ ]]
}

@test "shlib::time_elapsed with compact format" {
    local start
    start=$(shlib::time_now)
    run shlib::time_elapsed "$start" compact
    [[ "$status" -eq 0 ]]
    [[ "$output" =~ ^[0-9]+s$ ]]
}

@test "shlib::time_elapsed with future timestamp long format" {
    local start re
    start=$(($(shlib::time_now) + 90))
    # Allow clock drift between the two reads: -90s plus a second or two
    re='^-1 minute, [23][0-9] seconds$'
    run shlib::time_elapsed "$start" long
    [[ "$status" -eq 0 ]]
    [[ "$output" =~ $re ]]
}

@test "shlib::time_elapsed with future timestamp shows negative" {
    local start re
    start=$(($(shlib::time_now) + 90))
    re='^-1m [23][0-9]s$'
    run shlib::time_elapsed "$start"
    [[ "$status" -eq 0 ]]
    [[ "$output" =~ $re ]]
}

@test "shlib::time_elapsed with long format" {
    local start
    start=$(shlib::time_now)
    run shlib::time_elapsed "$start" long
    [[ "$status" -eq 0 ]]
    [[ "$output" =~ second ]]
}

@test "shlib::time_elapsed with past timestamp" {
    local start re
    start=$(($(shlib::time_now) - 3661))
    # Allow clock drift between the two reads: 3661s plus a second or two
    re='^1h 1m [0-9]+s$'
    run shlib::time_elapsed "$start"
    [[ "$status" -eq 0 ]]
    [[ "$output" =~ $re ]]
}
