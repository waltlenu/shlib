# @description Convert a string to lowercase
# @arg $1 string The string to convert
# @stdout The lowercase string
# @exitcode 0 Always succeeds
# @example
#   shlib::str_tolower "HELLO"
shlib::str_tolower() {
    local _shlib_str="$1"
    printf '%s\n' "${_shlib_str,,}"
}
