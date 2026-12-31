@test "shlib::msg_warnn outputs with timestamp to stdout" {
    run shlib::msg_warnn "test message"
    check_timestamp_prefix "$output"
    [[ "${output}" == *"] warning: test message" ]]
    local lines
    lines=$(shlib::msg_warnn "test message" 2>&1 | wc -l)
    [[ "$lines" -eq 0 ]]
}
