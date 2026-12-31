# @description Print a pending status indicator (without newline)
# @arg $@ string The message to print
# @stdout Yellow hourglass followed by message
# @exitcode 0 On success
# @example
#   shlib::msg_statuspendingn "Waiting..."
shlib::msg_statuspendingn() {
    local IFS=' '
    printf '\033[33m⏳\033[0m  %s' "$*"
}
