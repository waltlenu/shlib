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

@test "shlib::msg_statusfailn omits newline" {
    line_count=$(shlib::msg_statusfailn "Error" | wc -l)
    [[ "$line_count" -eq 0 ]]
}
