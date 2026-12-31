# @description Sort an array in place (lexicographic order)
# @arg $1 string The name of the array variable (without $)
# @exitcode 0 On success
# @example
#   my_array=(cherry apple banana)
#   shlib::arr_sort my_array
#   # my_array is now (apple banana cherry)
shlib::arr_sort() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    # Pure-bash insertion sort: handles empty elements, glob characters
    # and embedded newlines, and needs no external commands.
    # LC_ALL=C makes [[ < ]] byte-wise, matching the documented
    # lexicographic order regardless of the caller's locale.
    local LC_ALL=C
    local -a _shlib_out=() _shlib_next=()
    local _shlib_elem _shlib_i _shlib_inserted
    for _shlib_elem in "${_shlib_ref[@]}"; do
        _shlib_next=()
        _shlib_inserted=0
        for _shlib_i in "${!_shlib_out[@]}"; do
            if [[ $_shlib_inserted -eq 0 && $_shlib_elem < "${_shlib_out[_shlib_i]}" ]]; then
                _shlib_next+=("$_shlib_elem")
                _shlib_inserted=1
            fi
            _shlib_next+=("${_shlib_out[_shlib_i]}")
        done
        [[ $_shlib_inserted -eq 0 ]] && _shlib_next+=("$_shlib_elem")
        _shlib_out=("${_shlib_next[@]}")
    done
    _shlib_ref=("${_shlib_out[@]}")
}
