# @description Join array elements into a single string with a separator
# @arg $1 string The name of the array variable (without $)
# @arg $2 string The separator to join with (default: " ")
# @stdout The joined string
# @exitcode 0 On success
# @example
#   my_array=(a b c)
#   shlib::arr_join my_array ","
#   # outputs: a,b,c
shlib::arr_join() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local _shlib_sep="${2- }"
    local _shlib_result=""
    local _shlib_first=1
    local _shlib_item

    for _shlib_item in "${_shlib_ref[@]}"; do
        if [[ $_shlib_first -eq 1 ]]; then
            _shlib_result="$_shlib_item"
            _shlib_first=0
        else
            _shlib_result="${_shlib_result}${_shlib_sep}${_shlib_item}"
        fi
    done

    printf '%s' "$_shlib_result"
}
