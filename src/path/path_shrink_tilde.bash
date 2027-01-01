# @description Shrink home directory prefix to tilde (~)
# @arg $1 string The path to shrink
# @stdout The path with $HOME replaced by ~
# @exitcode 0 On success
# @example
#   shlib::path_shrink_tilde "/home/user/documents"
#   # outputs: ~/documents
#   shlib::path_shrink_tilde "/home/user"
#   # outputs: ~
shlib::path_shrink_tilde() {
    local _shlib_path="$1"

    if [[ -z "$HOME" ]]; then
        printf '%s' "$_shlib_path"
        return 0
    fi

    if [[ "$_shlib_path" == "$HOME" ]]; then
        printf '~'
    elif [[ "$_shlib_path" == "$HOME"/* ]]; then
        printf '~%s' "${_shlib_path#"$HOME"}"
    else
        printf '%s' "$_shlib_path"
    fi
}
