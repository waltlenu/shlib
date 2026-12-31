# @description Print a colorized error message to stderr (without newline)
# @arg $@ string The error message to print
# @stderr The message prefixed with ISO8601 timestamp and red "error: "
# @exitcode 0 On success
# @example
#   shlib::msg_cerrorn "Something went wrong"
#   # outputs: [2024-01-01T12:00:00-05:00] error: Something went wrong (with ANSI color codes)
shlib::msg_cerrorn() {
    local IFS=' '
    local ts
    ts=$(date +%Y-%m-%dT%H:%M:%S%z)
    ts="${ts:0:22}:${ts:22}"
    printf '[%s] \033[31merror:\033[0m %s' "$ts" "$*" >&2
}
