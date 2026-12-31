@test "shlib::msg_einfon outputs emoji info with timestamp" {
    run shlib::msg_einfon "test message"
    check_timestamp_prefix "$output"
    [[ "${output}" == *"] ℹ️  test message" ]]
    local lines
    lines=$(shlib::msg_einfon "test message" 2>&1 | wc -l)
    [[ "$lines" -eq 0 ]]
}
