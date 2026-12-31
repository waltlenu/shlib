@test "shlib::msg_infon outputs message with timestamp" {
    run shlib::msg_infon "test message"
    check_timestamp_prefix "$output"
    [[ "${output}" == *"] info: test message" ]]
    local lines
    lines=$(shlib::msg_infon "test message" 2>&1 | wc -l)
    [[ "$lines" -eq 0 ]]
}
