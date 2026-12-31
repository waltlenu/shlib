# @description Run a command with a timeout
# @arg $1 int Timeout in seconds
# @arg $@ string The command and its arguments
# @stdout Command output (if any)
# @stderr Command errors (if any)
# @exitcode 0 Command completed successfully within timeout
# @exitcode 124 Command timed out
# @exitcode * Command's exit code if it completed before timeout
# @example
#   shlib::cmd_timeout 5 sleep 2    # succeeds
#   shlib::cmd_timeout 1 sleep 10   # times out with exit code 124
shlib::cmd_timeout() {
    local timeout="$1"
    shift

    # Validate timeout is a positive number
    if ! [[ "$timeout" =~ ^[0-9]+$ ]] || [[ "$timeout" -le 0 ]]; then
        return 1
    fi

    # Run command in background
    "$@" &
    local cmd_pid=$!

    # Start a watchdog timer in background
    # Redirect its fds so the sleep child, if orphaned when the watchdog is
    # killed, cannot hold the caller's stdout pipe open until the timeout
    (
        sleep "$timeout"
        kill -0 "$cmd_pid" 2>/dev/null && kill -TERM "$cmd_pid" 2>/dev/null
    ) </dev/null >/dev/null 2>&1 &
    local watchdog_pid=$!

    # Wait for command to complete; capture the status in condition
    # context so the library's set -e cannot abort before cleanup
    local exit_code=0
    if wait "$cmd_pid" 2>/dev/null; then
        exit_code=0
    else
        exit_code=$?
    fi

    # Kill the watchdog if command finished first
    if kill -0 "$watchdog_pid" 2>/dev/null; then
        kill "$watchdog_pid" 2>/dev/null
    fi
    wait "$watchdog_pid" 2>/dev/null || true

    # Check if command was killed by timeout (SIGTERM = 143, or we check if it was killed)
    if [[ $exit_code -eq 143 ]] || [[ $exit_code -eq 137 ]]; then
        return 124
    fi

    return $exit_code
}
