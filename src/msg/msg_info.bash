# @description Print an info message to stdout (with newline)
# @arg $@ string The info message to print
# @stdout The message prefixed with ISO8601 timestamp and "info: " followed by newline
# @exitcode 0 On success
# @example
#   shlib::msg_info "Processing complete"
#   # outputs: [2024-01-01T12:00:00-05:00] info: Processing complete
shlib::msg_info() {
    local IFS=' '
    local ts
    ts=$(date +%Y-%m-%dT%H:%M:%S%z)
    ts="${ts:0:22}:${ts:22}"
    printf '[%s] info: %s\n' "$ts" "$*"
}
