# @description Insert an element at a specific index in an array
# @arg $1 string The name of the array variable (without $)
# @arg $2 int The index at which to insert
# @arg $3 string The element to insert
# @exitcode 0 Always succeeds
# @example
#   my_array=(a b c d)
#   shlib::arr_insert my_array 2 "X"
#   # my_array is now (a b X c d)
shlib::arr_insert() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local _shlib_index="$2"
    local _shlib_element="$3"
    local -a _shlib_out=()
    local _shlib_len _shlib_idx

    _shlib_len=${#_shlib_ref[@]}

    # Clamp index to valid range
    [[ $_shlib_index -lt 0 ]] && _shlib_index=0
    [[ $_shlib_index -gt $_shlib_len ]] && _shlib_index=$_shlib_len

    # Build new array with element inserted
    for ((_shlib_idx = 0; _shlib_idx < _shlib_index; _shlib_idx++)); do
        _shlib_out+=("${_shlib_ref[_shlib_idx]}")
    done

    _shlib_out+=("$_shlib_element")

    for ((_shlib_idx = _shlib_index; _shlib_idx < _shlib_len; _shlib_idx++)); do
        _shlib_out+=("${_shlib_ref[_shlib_idx]}")
    done

    _shlib_ref=("${_shlib_out[@]}")
}
