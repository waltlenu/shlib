# @description Print a warning message to stdout (without newline)
# @arg $@ string The warning message to print
# @stdout The message prefixed with ISO8601 timestamp and "warning: "
# @exitcode 0 On success
# @example
#   shlib::msg_warnn "This might cause issues"
#   # outputs: [2024-01-01T12:00:00-05:00] warning: This might cause issues
shlib::msg_warnn() {
    local IFS=' '
    local ts
    ts=$(date +%Y-%m-%dT%H:%M:%S%z)
    ts="${ts:0:22}:${ts:22}"
    printf '[%s] warning: %s' "$ts" "$*"
}
