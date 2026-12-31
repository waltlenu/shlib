@test "shlib::msg_error outputs with timestamp to stderr" {
    run shlib::msg_error "test message"
    check_timestamp_prefix "$output"
    [[ "${output}" == *"] error: test message" ]]
    local lines
    lines=$(shlib::msg_error "test message" 2>&1 | wc -l)
    [[ "$lines" -eq 1 ]]
}

@test "shlib::msg_error with empty message" {
    run shlib::msg_error ""
    check_timestamp_prefix "$output"
    [[ "${output}" == *"] error: " ]]
}

@test "shlib::msg_error with multiple arguments concatenates" {
    run shlib::msg_error "a" "b" "c"
    check_timestamp_prefix "$output"
    [[ "${output}" == *"] error: a b c" ]]
}

@test "shlib::msg_error with special characters" {
    run shlib::msg_error $'line1\nline2'
    check_timestamp_prefix "$output"
    [[ "${output}" == *"] error: line1"$'\n'"line2" ]]
}

@test "shlib::msg_error with glob quotes and percent characters" {
    run shlib::msg_error 'a*b "quoted" %s %n'
    check_timestamp_prefix "$output"
    [[ "${output}" == *"] error: a*b \"quoted\" %s %n" ]]
}

@test "shlib::msg_error writes only to stderr" {
    local out
    out=$(shlib::msg_error "test" 2>/dev/null)
    [[ -z "$out" ]]
}
