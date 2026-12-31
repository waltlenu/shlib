@test "shlib::msg_ewarnn outputs emoji warning with timestamp" {
    run shlib::msg_ewarnn "test message"
    check_timestamp_prefix "$output"
    [[ "${output}" == *"] ⚠️  test message" ]]
    local lines
    lines=$(shlib::msg_ewarnn "test message" 2>&1 | wc -l)
    [[ "$lines" -eq 0 ]]
}
