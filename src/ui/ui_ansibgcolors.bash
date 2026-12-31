# @description Display 16 background ANSI color codes (40-47, 100-107)
# @stdout A formatted table showing background colors
# @exitcode 0 On success
# @example
#   shlib::ui_ansibgcolors
shlib::ui_ansibgcolors() {
    local fg i

    printf '\033[1m%s\033[0m\n' "Background Colors"
    printf '%-20s %-10s %s\n' "Color" "Code" "Example"
    printf '%s\n' "-----------------------------------------------"
    for i in "${!SHLIB_ANSI_BGCODES[@]}"; do
        # Explicit contrast table: light backgrounds (yellow, cyan, white)
        # get black text; all others get bright white text
        case "${SHLIB_ANSI_BGCODES[$i]}" in
            43 | 46 | 47 | 103 | 106 | 107) fg=30 ;;
            *) fg=97 ;;
        esac
        printf '%-20s %-10s \033[%s;%sm Sample Text \033[0m\n' "${SHLIB_ANSI_COLORNAMES[$i]}" "${SHLIB_ANSI_BGCODES[$i]}" "${SHLIB_ANSI_BGCODES[$i]}" "$fg"
    done
}
