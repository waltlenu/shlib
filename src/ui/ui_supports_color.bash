# @description Check if the terminal supports color output
# @exitcode 0 Terminal supports color
# @exitcode 1 Terminal does not support color
# @example
#   if shlib::ui_supports_color; then
#       shlib::msg_cinfo "This message will be colored"
#   else
#       shlib::msg_info "This message will be plain"
#   fi
shlib::ui_supports_color() {
    # Check NO_COLOR environment variable (https://no-color.org/)
    if [[ -n "${NO_COLOR:-}" ]]; then
        return 1
    fi

    # Check if stdout is a terminal
    if [[ ! -t 1 ]]; then
        return 1
    fi

    # Check TERM is set and not "dumb"
    if [[ -z "${TERM:-}" ]] || [[ "$TERM" == "dumb" ]]; then
        return 1
    fi

    return 0
}
