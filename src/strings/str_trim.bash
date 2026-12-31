# @description Remove leading and trailing whitespace from a string
# @arg $1 string The string to trim
# @stdout The trimmed string
# @exitcode 0 On success
# @example
#   shlib::str_trim "  hello world  "
shlib::str_trim() {
    local _shlib_str="$1"
    _shlib_str="${_shlib_str#"${_shlib_str%%[![:space:]]*}"}"
    _shlib_str="${_shlib_str%"${_shlib_str##*[![:space:]]}"}"
    printf '%s\n' "$_shlib_str"
}
