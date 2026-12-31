# @description Print an error message to stderr (with newline)
# @arg $@ string The error message to print
# @stderr The message prefixed with ISO8601 timestamp and "error: " followed by newline
# @exitcode 0 On success
# @example
#   shlib::msg_error "Something went wrong"
#   # outputs: [2024-01-01T12:00:00-05:00] error: Something went wrong
shlib::msg_error() {
    local IFS=' '
    local ts
    ts=$(date +%Y-%m-%dT%H:%M:%S%z)
    ts="${ts:0:22}:${ts:22}"
    printf '[%s] error: %s\n' "$ts" "$*" >&2
}
