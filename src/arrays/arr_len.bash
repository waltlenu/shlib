# @description Get the number of elements in an array
# @arg $1 string The name of the array variable (without $)
# @stdout The number of elements in the array
# @exitcode 0 Always succeeds
# @example
#   my_array=(a b c d e)
#   shlib::arr_len my_array  # outputs 5
shlib::arr_len() {
    # declare -p prints no "=" for declared-but-unset variables; treat
    # those (and never-declared names) as empty arrays
    if [[ $(declare -p "$1" 2>/dev/null) != *"="* ]]; then
        echo 0
        return 0
    fi
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    echo "${#_shlib_ref[@]}"
}
