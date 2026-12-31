@test "shlib::msg_einfo outputs emoji info with timestamp" {
    run shlib::msg_einfo "test message"
    check_timestamp_prefix "$output"
    [[ "${output}" == *"] ℹ️  test message" ]]
    local lines
    lines=$(shlib::msg_einfo "test message" 2>&1 | wc -l)
    [[ "$lines" -eq 1 ]]
}

@test "shlib::msg_einfo with empty message" {
    run shlib::msg_einfo ""
    check_timestamp_prefix "$output"
    [[ "${output}" == *"] ℹ️  " ]]
}

@test "shlib::msg_einfon outputs emoji info with timestamp" {
    run shlib::msg_einfon "test message"
    check_timestamp_prefix "$output"
    [[ "${output}" == *"] ℹ️  test message" ]]
    local lines
    lines=$(shlib::msg_einfon "test message" 2>&1 | wc -l)
    [[ "$lines" -eq 0 ]]
}
