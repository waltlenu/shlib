@test "shlib::msg_statusfail shows red X" {
    run shlib::msg_statusfail "Error"
    [[ "$status" -eq 0 ]]
    [[ "$output" == *"✖"* ]]
    [[ "$output" == *"Error"* ]]
    local lines
    lines=$(shlib::msg_statusfail "Error" 2>&1 | wc -l)
    [[ "$lines" -eq 1 ]]
}

@test "shlib::msg_statusfail with empty message" {
    run shlib::msg_statusfail ""
    [[ "$status" -eq 0 ]]
    [[ "$output" == *"✖"* ]]
}

@test "shlib::msg_statusfail writes only to stdout" {
    local out
    out=$(shlib::msg_statusfail "Error" 2>/dev/null)
    [[ -n "$out" ]]
}
