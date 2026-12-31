# @description Get the number of elements in an array
# @arg $1 string The name of the array variable (without $)
# @stdout The number of elements in the array
# @exitcode 0 On success
# @example
#   my_array=(a b c d e)
#   shlib::arr_len my_array  # outputs 5
shlib::arr_len() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    # -v covers arrays with element 0 set; the declare -p fallback (which
    # prints no "=" for declared-but-unset names) covers empty, sparse and
    # unset arrays. The subshell only runs on that rare fallback path.
    if [[ -v $1 || $(declare -p "$1" 2>/dev/null) == *"="* ]]; then
        printf '%s\n' "${#_shlib_ref[@]}"
        return 0
    fi
    printf '0\n'
}
