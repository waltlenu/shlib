@test "shlib::msg_cinfon outputs colorized info with timestamp" {
    run shlib::msg_cinfon "test message"
    check_timestamp_prefix "$output"
    [[ "${output}" == *$'] \033[34minfo:\033[0m test message' ]]
    local lines
    lines=$(shlib::msg_cinfon "test message" 2>&1 | wc -l)
    [[ "$lines" -eq 0 ]]
}

@test "shlib::msg_cinfon with empty message" {
    run shlib::msg_cinfon ""
    check_timestamp_prefix "$output"
    [[ "${output}" == *$'] \033[34minfo:\033[0m ' ]]
}

@test "shlib::msg_cinfon with multiple arguments concatenates" {
    run shlib::msg_cinfon "a" "b" "c"
    check_timestamp_prefix "$output"
    [[ "${output}" == *$'] \033[34minfo:\033[0m a b c' ]]
}
