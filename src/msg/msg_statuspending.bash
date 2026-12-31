# @description Print a pending status indicator (with newline)
# @arg $@ string The message to print
# @stdout Yellow hourglass followed by message and newline
# @exitcode 0 On success
# @example
#   shlib::msg_statuspending "Waiting..."
shlib::msg_statuspending() {
    local IFS=' '
    printf '\033[33m⏳\033[0m  %s\n' "$*"
}
