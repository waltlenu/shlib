# @description Print a failure status indicator (with newline)
# @arg $@ string The message to print
# @stdout Red X followed by message and newline
# @exitcode 0 Always succeeds
# @example
#   shlib::msg_statusfail "Task failed"
shlib::msg_statusfail() {
    shlib::msg_statusfailn "$@"
    echo
}
