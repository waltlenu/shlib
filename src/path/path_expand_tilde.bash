# @description Expand leading tilde (~) to the home directory
# @arg $1 string The path to expand
# @stdout The path with ~ expanded to $HOME
# @exitcode 0 On success
# @example
#   shlib::path_expand_tilde "~/documents"
#   # outputs: /home/user/documents
#   shlib::path_expand_tilde "~"
#   # outputs: /home/user
shlib::path_expand_tilde() {
    local _shlib_path="$1"

    if [[ "$_shlib_path" == "~" ]]; then
        printf '%s' "$HOME"
    elif [[ "$_shlib_path" == "~"/* ]]; then
        printf '%s%s' "$HOME" "${_shlib_path:1}"
    else
        printf '%s' "$_shlib_path"
    fi
}
