@test "shlib::time_add handles all units singular and plural" {
    local -a units=(day days hour hours minute minutes second seconds week weeks)
    local -a want=(87400 87400 4600 4600 1060 1060 1001 1001 605800 605800)
    local i output
    for ((i = 0; i < ${#units[@]}; i++)); do
        output=$(shlib::time_add 1000 1 "${units[$i]}")
        if [[ "$output" != "${want[$i]}" ]]; then
            printf 'time_add 1000 1 %s: expected %s, got %s\n' "${units[$i]}" "${want[$i]}" "$output" >&2
            return 1
        fi
    done
}

@test "shlib::time_add subtracts with negative amount" {
    run shlib::time_add 1000 -1 hours
    [[ "$output" == "-2600" ]]
}

@test "shlib::time_add unknown unit fails" {
    run shlib::time_add 1000 60 unknown
    [[ "$status" -eq 1 ]]
    [[ "$output" == *"unknown unit"* ]]
}

@test "shlib::time_add with large amounts" {
    run shlib::time_add 0 365 days
    [[ "$output" == "31536000" ]]
}

@test "shlib::time_add with zero amount" {
    run shlib::time_add 1000 0 days
    [[ "$output" == "1000" ]]
}

@test "shlib::time_add rejects non-integer input" {
    run shlib::time_add 1000 abc days
    [[ "$status" -eq 1 ]]
    run shlib::time_add abc 1 days
    [[ "$status" -eq 1 ]]
}

@test "shlib::time_add rejects missing arguments" {
    run shlib::time_add 1000 1
    [[ "$status" -eq 1 ]]
}
