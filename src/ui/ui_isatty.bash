# @description Check if stdout is connected to a terminal
# @exitcode 0 stdout is a terminal (tty)
# @exitcode 1 stdout is not a terminal
# @example
#   if shlib::ui_isatty; then
#       echo "Running interactively"
#   fi
shlib::ui_isatty() {
    [[ -t 1 ]]
}
