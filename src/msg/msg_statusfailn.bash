# @description Print a failure status indicator (without newline)
# @arg $@ string The message to print
# @stdout Red X followed by message
# @exitcode 0 On success
# @example
#   shlib::msg_statusfailn "Task failed"
shlib::msg_statusfailn() {
    local IFS=' '
    printf '\033[31m✖\033[0m  %s' "$*"
}
