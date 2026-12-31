@test "shlib::msg_errorn outputs with timestamp to stderr" {
    run shlib::msg_errorn "test message"
    check_timestamp_prefix "$output"
    [[ "${output}" == *"] error: test message" ]]
    local lines
    lines=$(shlib::msg_errorn "test message" 2>&1 | wc -l)
    [[ "$lines" -eq 0 ]]
}
