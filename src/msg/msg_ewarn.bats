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

@test "shlib::msg_ewarn writes only to stdout" {
    local out
    out=$(shlib::msg_ewarn "test" 2>/dev/null)
    [[ -n "$out" ]]
}
