@test "shlib::msg_cwarnn outputs colorized warning with timestamp" {
    run shlib::msg_cwarnn "test message"
    check_timestamp_prefix "$output"
    [[ "${output}" == *$'] \033[33mwarning:\033[0m test message' ]]
    local lines
    lines=$(shlib::msg_cwarnn "test message" 2>&1 | wc -l)
    [[ "$lines" -eq 0 ]]
}

@test "shlib::msg_cwarnn with empty message" {
    run shlib::msg_cwarnn ""
    check_timestamp_prefix "$output"
    [[ "${output}" == *$'] \033[33mwarning:\033[0m ' ]]
}

@test "shlib::msg_cwarnn with multiple arguments concatenates" {
    run shlib::msg_cwarnn "a" "b" "c"
    check_timestamp_prefix "$output"
    [[ "${output}" == *$'] \033[33mwarning:\033[0m a b c' ]]
}
