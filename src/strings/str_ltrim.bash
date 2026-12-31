# @description Remove leading whitespace from a string
# @arg $1 string The string to trim
# @stdout The string with leading whitespace removed
# @exitcode 0 On success
# @example
#   shlib::str_ltrim "  hello world"
shlib::str_ltrim() {
    local _shlib_str="$1"
    printf '%s\n' "${_shlib_str#"${_shlib_str%%[![:space:]]*}"}"
}
