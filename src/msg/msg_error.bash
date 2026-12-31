# @description Print an error message to stderr (with newline)
# @arg $@ string The error message to print
# @stderr The message prefixed with ISO8601 timestamp and "error: " followed by newline
# @exitcode 0 Always succeeds
# @example
#   shlib::msg_error "Something went wrong"
#   # outputs: [2024-01-01T12:00:00-05:00] error: Something went wrong
shlib::msg_error() {
    local ts
    ts=$(date +%Y-%m-%dT%H:%M:%S%z | sed 's/\([+-][0-9][0-9]\)\([0-9][0-9]\)$/\1:\2/')
    printf '[%s] error: %s\n' "$ts" "$*" >&2
}
