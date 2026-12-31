@test "shlib::msg_cinfo outputs colorized info with timestamp" {
    run shlib::msg_cinfo "test message"
    check_timestamp_prefix "$output"
    [[ "${output}" == *$'] \033[34minfo:\033[0m test message' ]]
    local lines
    lines=$(shlib::msg_cinfo "test message" 2>&1 | wc -l)
    [[ "$lines" -eq 1 ]]
}

@test "shlib::msg_cinfo with empty message" {
    run shlib::msg_cinfo ""
    check_timestamp_prefix "$output"
    [[ "${output}" == *$'] \033[34minfo:\033[0m ' ]]
}

@test "shlib::msg_cinfo with multiple arguments concatenates" {
    run shlib::msg_cinfo "a" "b" "c"
    check_timestamp_prefix "$output"
    [[ "${output}" == *$'] \033[34minfo:\033[0m a b c' ]]
}
