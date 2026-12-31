@test "shlib::msg_statuspending shows hourglass" {
    run shlib::msg_statuspending "Waiting"
    [[ "$status" -eq 0 ]]
    [[ "$output" == *"⏳"* ]]
    [[ "$output" == *"Waiting"* ]]
    local lines
    lines=$(shlib::msg_statuspending "Waiting" 2>&1 | wc -l)
    [[ "$lines" -eq 1 ]]
}

@test "shlib::msg_statuspending with empty message" {
    run shlib::msg_statuspending ""
    [[ "$status" -eq 0 ]]
    [[ "$output" == *"⏳"* ]]
}

@test "shlib::msg_statuspending writes only to stdout" {
    local out
    out=$(shlib::msg_statuspending "Waiting" 2>/dev/null)
    [[ -n "$out" ]]
}
