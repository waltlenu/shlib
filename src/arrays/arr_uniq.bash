# @description Remove duplicate elements from an array (keeps first occurrence)
# @arg $1 string The name of the array variable (without $)
# @exitcode 0 On success
# @example
#   my_array=(a b a c b d)
#   shlib::arr_uniq my_array
#   # my_array is now (a b c d)
shlib::arr_uniq() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local -a _shlib_out=()
    local _shlib_len=${#_shlib_ref[@]}
    [[ $_shlib_len -eq 0 ]] && return 0

    local _shlib_idx _shlib_elem _shlib_found _shlib_j
    local _shlib_out_len=0
    for ((_shlib_idx = 0; _shlib_idx < _shlib_len; _shlib_idx++)); do
        _shlib_elem="${_shlib_ref[_shlib_idx]}"
        _shlib_found=0
        for ((_shlib_j = 0; _shlib_j < _shlib_out_len; _shlib_j++)); do
            if [[ "${_shlib_out[_shlib_j]}" == "$_shlib_elem" ]]; then
                _shlib_found=1
                break
            fi
        done
        if [[ $_shlib_found -eq 0 ]]; then
            _shlib_out+=("$_shlib_elem")
            ((++_shlib_out_len))
        fi
    done

    _shlib_ref=("${_shlib_out[@]}")
}
