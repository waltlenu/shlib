# @description Print array elements on one line with a separator (no trailing newline)
# @arg $1 string The name of the array variable (without $)
# @arg $2 string The separator (default: " ")
# @stdout Array elements joined by separator, without trailing newline
# @exitcode 0 On success
# @example
#   my_array=(a b c)
#   shlib::arr_printn my_array      # outputs "a b c" (no newline)
#   shlib::arr_printn my_array ","  # outputs "a,b,c" (no newline)
shlib::arr_printn() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local _shlib_sep="${2:- }"
    local _shlib_first=1 _shlib_elem
    for _shlib_elem in "${_shlib_ref[@]}"; do
        if [[ $_shlib_first -eq 1 ]]; then
            _shlib_first=0
        else
            printf '%s' "$_shlib_sep"
        fi
        printf '%s' "$_shlib_elem"
    done
}
