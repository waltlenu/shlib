@test "shlib::time_diff handles all units singular and plural" {
    local -a units=(day days hour hours minute minutes second seconds week weeks)
    local -a span=(86400 86400 3600 3600 60 60 1 1 604800 604800)
    local i output
    for ((i = 0; i < ${#units[@]}; i++)); do
        output=$(shlib::time_diff "$((span[i] * 2))" 0 "${units[$i]}")
        if [[ "$output" != "2" ]]; then
            printf 'time_diff %s 0 %s: expected 2, got %s\n' "$((span[i] * 2))" "${units[$i]}" "$output" >&2
            return 1
        fi
    done
}

@test "shlib::time_diff handles negative differences" {
    run shlib::time_diff 1000 2000
    [[ "$output" == "-1000" ]]
}

@test "shlib::time_diff negative difference in days" {
    run shlib::time_diff 0 172800 days
    [[ "$output" == "-2" ]]
}

@test "shlib::time_diff performs integer division" {
    run shlib::time_diff 90 0 minutes
    [[ "$output" == "1" ]]
}

@test "shlib::time_diff returns difference in seconds by default" {
    run shlib::time_diff 2000 1000
    [[ "$output" == "1000" ]]
}

@test "shlib::time_diff unknown unit fails" {
    run shlib::time_diff 2000 1000 unknown
    [[ "$status" -eq 1 ]]
    [[ "$output" == *"unknown unit"* ]]
}

@test "shlib::time_diff with zero difference" {
    run shlib::time_diff 1000 1000
    [[ "$output" == "0" ]]
}

@test "shlib::time_diff rejects non-integer input" {
    run shlib::time_diff 1000 abc
    [[ "$status" -eq 1 ]]
}

@test "shlib::time_diff rejects missing arguments" {
    run shlib::time_diff 1000
    [[ "$status" -eq 1 ]]
}
