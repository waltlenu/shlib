@test "shlib::cmd_timeout captures stdout" {
    run shlib::cmd_timeout 5 echo "hello"
    [[ "$status" -eq 0 ]]
    [[ "$output" = "hello" ]]
}

@test "shlib::cmd_timeout captured output returns before timeout" {
    local start end
    start=$(date +%s)
    run shlib::cmd_timeout 5 echo "hello"
    end=$(date +%s)
    [[ "$status" -eq 0 ]]
    [[ "$output" = "hello" ]]
    # Without the watchdog fd redirect, the orphaned sleep holds the output
    # pipe open and this takes the full 5s timeout
    [[ $((end - start)) -lt 3 ]]
}

@test "shlib::cmd_timeout fails with invalid timeout" {
    bats_require_minimum_version "1.5.0"
    run ! shlib::cmd_timeout 0 true
    run ! shlib::cmd_timeout -1 true
    run ! shlib::cmd_timeout abc true
}

@test "shlib::cmd_timeout returns 124 when command times out" {
    run shlib::cmd_timeout 1 sleep 10
    [[ "$status" -eq 124 ]]
}

@test "shlib::cmd_timeout returns command exit code on failure" {
    run shlib::cmd_timeout 5 bash -c 'exit 42'
    [[ "$status" -eq 42 ]]
}

@test "shlib::cmd_timeout returns command exit code on success" {
    run shlib::cmd_timeout 5 bash -c 'exit 0'
    [[ "$status" -eq 0 ]]
}

@test "shlib::cmd_timeout runs command that completes before timeout" {
    run shlib::cmd_timeout 5 true
    [[ "$status" -eq 0 ]]
}

@test "shlib::cmd_timeout succeeds under set -e" {
    # The watchdog wait must not abort a strict-mode caller with 143
    run bash -c "source '${PROJECT_DIR}/../shlib.bash'; shlib::cmd_timeout 5 true; echo reached"
    [[ "$status" -eq 0 ]]
    [[ "$output" == *"reached"* ]]
}

@test "shlib::cmd_timeout propagates failure under set -e" {
    run bash -c "source '${PROJECT_DIR}/../shlib.bash'; shlib::cmd_timeout 5 bash -c 'exit 3'"
    [[ "$status" -eq 3 ]]
}

@test "shlib::cmd_timeout does not confuse self-exit 143 with timeout" {
    run shlib::cmd_timeout 5 bash -c 'exit 143'
    [[ "$status" -eq 143 ]]
}

@test "shlib::cmd_timeout does not confuse self-exit 137 with timeout" {
    run shlib::cmd_timeout 5 bash -c 'exit 137'
    [[ "$status" -eq 137 ]]
}

@test "shlib::cmd_timeout with no command returns 1" {
    run shlib::cmd_timeout 5
    [[ "$status" -eq 1 ]]
}
