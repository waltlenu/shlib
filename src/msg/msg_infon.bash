# @description Print an info message to stdout (without newline)
# @arg $@ string The info message to print
# @stdout The message prefixed with ISO8601 timestamp and "info: "
# @exitcode 0 On success
# @example
#   shlib::msg_infon "Processing file"
#   # outputs: [2024-01-01T12:00:00-05:00] info: Processing file
shlib::msg_infon() {
    local IFS=' '
    local ts
    ts=$(date +%Y-%m-%dT%H:%M:%S%z)
    ts="${ts:0:22}:${ts:22}"
    printf '[%s] info: %s' "$ts" "$*"
}
