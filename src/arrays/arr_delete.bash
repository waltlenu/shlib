# @description Delete an element from an array by index
# @arg $1 string The name of the array variable (without $)
# @arg $2 int The index to delete
# @exitcode 0 On success
# @exitcode 1 Invalid index (negative, non-integer, or out of range)
# @example
#   my_array=(a b c d)
#   shlib::arr_delete my_array 1
#   # my_array is now (a c d)
shlib::arr_delete() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local _shlib_index="$2"
    # Index must be a non-negative integer within the array; normalize
    # leading zeros so arithmetic never treats them as octal
    if ! [[ "$_shlib_index" =~ ^[0-9]+$ ]]; then
        return 1
    fi
    _shlib_index=$((10#$_shlib_index))
    local _shlib_len=${#_shlib_ref[@]}
    ((_shlib_index < _shlib_len)) || return 1
    unset "_shlib_ref[$_shlib_index]"
    _shlib_ref=("${_shlib_ref[@]}")
}
