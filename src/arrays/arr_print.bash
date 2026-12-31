# @description Print array elements on one line with a separator
# @arg $1 string The name of the array variable (without $)
# @arg $2 string The separator (default: " ")
# @stdout Array elements joined by separator
# @exitcode 0 Always succeeds
# @example
#   my_array=(a b c)
#   shlib::arr_print my_array      # outputs "a b c"
#   shlib::arr_print my_array ","  # outputs "a,b,c"
shlib::arr_print() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local _shlib_sep="${2:- }"
    local _shlib_len=${#_shlib_ref[@]}
    [[ $_shlib_len -eq 0 ]] && return 0
    local _shlib_result="" _shlib_first=1 _shlib_elem
    for _shlib_elem in "${_shlib_ref[@]}"; do
        if [[ $_shlib_first -eq 1 ]]; then
            _shlib_result="$_shlib_elem"
            _shlib_first=0
        else
            _shlib_result="${_shlib_result}${_shlib_sep}${_shlib_elem}"
        fi
    done
    printf '%s\n' "$_shlib_result"
}
