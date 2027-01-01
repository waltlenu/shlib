# @description Print a debug message to stderr (only when SHLIB_DEBUG is set)
# @arg $@ string The debug message to print
# @stderr The message prefixed with ISO8601 timestamp and "debug: " followed by newline
# @exitcode 0 On success (message printed or suppressed)
# @example
#   export SHLIB_DEBUG=1
#   shlib::msg_debug "Processing item $i"
shlib::msg_debug() {
    if [[ -z "${SHLIB_DEBUG:-}" ]]; then
        return 0
    fi

    local IFS=' '
    local ts
    ts=$(date +%Y-%m-%dT%H:%M:%S%z)
    ts="${ts:0:22}:${ts:22}"
    printf '[%s] debug: %s\n' "$ts" "$*" >&2
}
