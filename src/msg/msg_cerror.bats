@test "shlib::msg_cerror outputs colorized error with timestamp to stderr" {
    run shlib::msg_cerror "test message"
    check_timestamp_prefix "$output"
    [[ "${output}" == *$'] \033[31merror:\033[0m test message' ]]
    local lines
    lines=$(shlib::msg_cerror "test message" 2>&1 | wc -l)
    [[ "$lines" -eq 1 ]]
}

@test "shlib::msg_cerror with empty message" {
    run shlib::msg_cerror ""
    check_timestamp_prefix "$output"
    [[ "${output}" == *$'] \033[31merror:\033[0m ' ]]
}

@test "shlib::msg_cerror writes only to stderr" {
    local out
    out=$(shlib::msg_cerror "test" 2>/dev/null)
    [[ -z "$out" ]]
}

@test "shlib::msg_cerror with multiple arguments concatenates" {
    run shlib::msg_cerror "a" "b" "c"
    check_timestamp_prefix "$output"
    [[ "${output}" == *$'] \033[31merror:\033[0m a b c' ]]
}
