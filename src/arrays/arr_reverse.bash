# @description Reverse an array in place
# @arg $1 string The name of the array variable (without $)
# @exitcode 0 Always succeeds
# @example
#   my_array=(a b c d)
#   shlib::arr_reverse my_array
#   # my_array is now (d c b a)
shlib::arr_reverse() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local -a _shlib_tmp=()
    local _shlib_i _shlib_len=${#_shlib_ref[@]}
    for ((_shlib_i = _shlib_len - 1; _shlib_i >= 0; _shlib_i--)); do
        _shlib_tmp+=("${_shlib_ref[_shlib_i]}")
    done
    _shlib_ref=("${_shlib_tmp[@]}")
}
