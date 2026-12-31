# @description Print a bold header message to stdout (with newline)
# @arg $@ string The header message to print
# @stdout The message in bold followed by newline
# @exitcode 0 Always succeeds
# @example
#   shlib::ui_header "Section Title"
shlib::ui_header() {
    printf '\033[1m%s\033[0m\n' "$*"
}
