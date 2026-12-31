# @description Print a failure status indicator (with newline)
# @arg $@ string The message to print
# @stdout Red X followed by message and newline
# @exitcode 0 On success
# @example
#   shlib::msg_statusfail "Task failed"
shlib::msg_statusfail() {
    local IFS=' '
    printf '\033[31m✖\033[0m  %s\n' "$*"
}
