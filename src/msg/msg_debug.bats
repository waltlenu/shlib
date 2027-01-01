@test "shlib::msg_debug produces no output when SHLIB_DEBUG is unset" {
    unset SHLIB_DEBUG
    run shlib::msg_debug "test message"
    [[ -z "$output" ]]
}

@test "shlib::msg_debug produces no output when SHLIB_DEBUG is empty" {
    SHLIB_DEBUG=
    run shlib::msg_debug "test message"
    [[ -z "$output" ]]
}

@test "shlib::msg_debug prints to stderr when SHLIB_DEBUG is set" {
    export SHLIB_DEBUG=1
    run shlib::msg_debug "test message" 2>&1
    [[ "$output" == *"debug: test message"* ]]
    unset SHLIB_DEBUG
}

@test "shlib::msg_debug includes timestamp" {
    export SHLIB_DEBUG=1
    run shlib::msg_debug "test" 2>&1
    [[ "$output" == *"] debug: test"* ]]
    unset SHLIB_DEBUG
}

@test "shlib::msg_debug handles multiple arguments" {
    export SHLIB_DEBUG=1
    run shlib::msg_debug "hello" "world" 2>&1
    [[ "$output" == *"debug: hello world"* ]]
    unset SHLIB_DEBUG
}
