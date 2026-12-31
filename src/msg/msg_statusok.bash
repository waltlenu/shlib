# @description Print a success status indicator (with newline)
# @arg $@ string The message to print
# @stdout Green checkmark followed by message and newline
# @exitcode 0 On success
# @example
#   shlib::msg_statusok "Task completed"
shlib::msg_statusok() {
    local IFS=' '
    printf '\033[32m✔\033[0m  %s\n' "$*"
}
