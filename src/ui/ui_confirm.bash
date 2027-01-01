# @description Prompt user for y/n confirmation
# @arg $1 string The prompt message
# @arg $2 string Optional: default answer "y" or "n" (default: "n")
# @exitcode 0 User confirmed (answered y/yes)
# @exitcode 1 User denied (answered n/no) or default
# @example
#   if shlib::ui_confirm "Delete all files?"; then
#       echo "Deleting..."
#   fi
shlib::ui_confirm() {
    local _shlib_prompt="$1"
    local _shlib_default="${2:-n}"
    local _shlib_reply

    if [[ "$_shlib_default" == "y" ]]; then
        _shlib_prompt="$_shlib_prompt [Y/n] "
    else
        _shlib_prompt="$_shlib_prompt [y/N] "
    fi

    read -r -p "$_shlib_prompt" _shlib_reply

    if [[ -z "$_shlib_reply" ]]; then
        _shlib_reply="$_shlib_default"
    fi

    case "$_shlib_reply" in
        [yY] | [yY][eE][sS])
            return 0
            ;;
        *)
            return 1
            ;;
    esac
}
