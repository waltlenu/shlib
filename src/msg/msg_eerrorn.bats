@test "shlib::msg_eerrorn outputs emoji error with timestamp to stderr" {
    run shlib::msg_eerrorn "test message"
    check_timestamp_prefix "$output"
    [[ "${output}" == *"] ❌️  test message" ]]
    local lines
    lines=$(shlib::msg_eerrorn "test message" 2>&1 | wc -l)
    [[ "$lines" -eq 0 ]]
}
