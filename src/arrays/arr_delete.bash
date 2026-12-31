# @description Delete an element from an array by index
# @arg $1 string The name of the array variable (without $)
# @arg $2 int The index to delete
# @exitcode 0 Always succeeds
# @example
#   my_array=(a b c d)
#   shlib::arr_delete my_array 1
#   # my_array is now (a c d)
shlib::arr_delete() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local _shlib_index="$2"
    unset "_shlib_ref[$_shlib_index]"
    _shlib_ref=("${_shlib_ref[@]}")
}
