# @description Print a bold header message to stdout (without newline)
# @arg $@ string The header message to print
# @stdout The message in bold
# @exitcode 0 Always succeeds
# @example
#   shlib::ui_headern "Section Title"
shlib::ui_headern() {
    printf '\033[1m%s\033[0m' "$*"
}
