# @description Sort an array in place (lexicographic order)
# @arg $1 string The name of the array variable (without $)
# @exitcode 0 Always succeeds
# @example
#   my_array=(cherry apple banana)
#   shlib::arr_sort my_array
#   # my_array is now (apple banana cherry)
shlib::arr_sort() {
    local -n _shlib_ref="$1"
    local _shlib_len=${#_shlib_ref[@]}
    [[ $_shlib_len -eq 0 ]] && return 0
    # Prefix each element so empty elements survive line-based sorting;
    # mapfile avoids word splitting and glob expansion of the results
    local -a _shlib_sorted=()
    mapfile -t _shlib_sorted < <(printf 'x%s\n' "${_shlib_ref[@]}" | sort)
    local _shlib_i
    for ((_shlib_i = 0; _shlib_i < _shlib_len; _shlib_i++)); do
        _shlib_sorted[_shlib_i]="${_shlib_sorted[_shlib_i]#x}"
    done
    _shlib_ref=("${_shlib_sorted[@]}")
}
