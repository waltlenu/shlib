@test "shlib::msg_cwarn outputs colorized warning with timestamp" {
    run shlib::msg_cwarn "test message"
    check_timestamp_prefix "$output"
    [[ "${output}" == *$'] \033[33mwarning:\033[0m test message' ]]
    local lines
    lines=$(shlib::msg_cwarn "test message" 2>&1 | wc -l)
    [[ "$lines" -eq 1 ]]
}

@test "shlib::msg_cwarn with empty message" {
    run shlib::msg_cwarn ""
    check_timestamp_prefix "$output"
    [[ "${output}" == *$'] \033[33mwarning:\033[0m ' ]]
}

@test "shlib::msg_cwarn writes only to stdout" {
    local out
    out=$(shlib::msg_cwarn "test" 2>/dev/null)
    [[ -n "$out" ]]
}

@test "shlib::msg_cwarn with multiple arguments concatenates" {
    run shlib::msg_cwarn "a" "b" "c"
    check_timestamp_prefix "$output"
    [[ "${output}" == *$'] \033[33mwarning:\033[0m a b c' ]]
}
