# @description Print array elements one per line
# @arg $1 string The name of the array variable (without $)
# @stdout Each array element on its own line
# @exitcode 0 On success
# @example
#   my_array=(a b c)
#   shlib::arr_print my_array
#   # outputs:
#   # a
#   # b
#   # c
shlib::arr_print() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    [[ ${#_shlib_ref[@]} -eq 0 ]] && return 0
    printf '%s\n' "${_shlib_ref[@]}"
}
