@test "shlib::msg_ewarn outputs emoji warning with timestamp" {
    run shlib::msg_ewarn "test message"
    check_timestamp_prefix "$output"
    [[ "${output}" == *"] ⚠️  test message" ]]
    local lines
    lines=$(shlib::msg_ewarn "test message" 2>&1 | wc -l)
    [[ "$lines" -eq 1 ]]
}

@test "shlib::msg_ewarn with empty message" {
    run shlib::msg_ewarn ""
    check_timestamp_prefix "$output"
    [[ "${output}" == *"] ⚠️  " ]]
}

@test "shlib::msg_ewarnn outputs emoji warning with timestamp" {
    run shlib::msg_ewarnn "test message"
    check_timestamp_prefix "$output"
    [[ "${output}" == *"] ⚠️  test message" ]]
    local lines
    lines=$(shlib::msg_ewarnn "test message" 2>&1 | wc -l)
    [[ "$lines" -eq 0 ]]
}
