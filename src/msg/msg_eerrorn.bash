# @description Print an emoji error message to stderr (without newline)
# @arg $@ string The error message to print
# @stderr The message prefixed with ISO8601 timestamp and "❌️  "
# @exitcode 0 On success
# @example
#   shlib::msg_eerrorn "Something went wrong"
#   # outputs: [2024-01-01T12:00:00-05:00] ❌️  Something went wrong
shlib::msg_eerrorn() {
    local IFS=' '
    local ts
    ts=$(date +%Y-%m-%dT%H:%M:%S%z)
    ts="${ts:0:22}:${ts:22}"
    printf '[%s] ❌️  %s' "$ts" "$*" >&2
}
