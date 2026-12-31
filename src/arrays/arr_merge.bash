# @description Merge multiple arrays into a destination array
# @arg $1 string The name of the destination array variable (without $)
# @arg $@ string Names of source arrays to merge (without $)
# @exitcode 0 Always succeeds
# @example
#   arr1=(a b)
#   arr2=(c d)
#   arr3=(e f)
#   shlib::arr_merge result arr1 arr2 arr3
#   # result is now (a b c d e f)
shlib::arr_merge() {
    # shellcheck disable=SC2178
    local -n _shlib_dest="$1"
    shift

    # Initialize destination as empty
    _shlib_dest=()

    local _shlib_src_name
    for _shlib_src_name in "$@"; do
        local -n _shlib_src="$_shlib_src_name"
        _shlib_dest+=("${_shlib_src[@]}")
    done
}
