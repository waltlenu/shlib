# @description Run a command with a timeout (only the direct child is killed; grandchildren may survive)
# @arg $1 int Timeout in seconds
# @arg $@ string The command and its arguments
# @stdout Command output (if any)
# @stderr Command errors (if any)
# @exitcode 0 Command completed successfully within timeout
# @exitcode 1 Invalid timeout or missing arguments
# @exitcode 124 Command timed out
# @exitcode * Command's exit code if it completed before timeout
# @example
#   shlib::cmd_timeout 5 sleep 2    # succeeds
#   shlib::cmd_timeout 1 sleep 10   # times out with exit code 124
shlib::cmd_timeout() {
    # Requires a timeout and at least one command argument
    if [[ $# -lt 2 ]]; then
        return 1
    fi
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
    local watchdog_status=0
    wait "$watchdog_pid" 2>/dev/null || watchdog_status=$?

    # Determine "timed out" from the watchdog's state, not the command's
    # exit code: a command may exit 143/137 on its own. Watchdog status 0
    # means it fired and killed the command; 143 means we killed it after
    # the command finished; 1 means the command was already gone.
    if [[ $watchdog_status -eq 0 ]]; then
        return 124
    fi

    return $exit_code
}
