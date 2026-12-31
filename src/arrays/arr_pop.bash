# @description Remove the last element from an array
# @arg $1 string The name of the array variable (without $)
# @exitcode 0 Always succeeds
# @example
#   my_array=(a b c d)
#   shlib::arr_pop my_array
#   # my_array is now (a b c)
shlib::arr_pop() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local _shlib_len=${#_shlib_ref[@]}
    [[ $_shlib_len -eq 0 ]] && return 0
    unset "_shlib_ref[$((_shlib_len - 1))]"
}
