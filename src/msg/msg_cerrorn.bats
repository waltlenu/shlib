@test "shlib::msg_cerrorn outputs colorized error with timestamp to stderr" {
    run shlib::msg_cerrorn "test message"
    check_timestamp_prefix "$output"
    [[ "${output}" == *$'] \033[31merror:\033[0m test message' ]]
    local lines
    lines=$(shlib::msg_cerrorn "test message" 2>&1 | wc -l)
    [[ "$lines" -eq 0 ]]
}

@test "shlib::msg_cerrorn with empty message" {
    run shlib::msg_cerrorn ""
    check_timestamp_prefix "$output"
    [[ "${output}" == *$'] \033[31merror:\033[0m ' ]]
}

@test "shlib::msg_cerrorn with multiple arguments concatenates" {
    run shlib::msg_cerrorn "a" "b" "c"
    check_timestamp_prefix "$output"
    [[ "${output}" == *$'] \033[31merror:\033[0m a b c' ]]
}
