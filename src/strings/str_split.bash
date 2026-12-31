# @description Split a string into an array using a separator
# @arg $1 string The name of the array variable to store results (without $)
# @arg $2 string The string to split
# @arg $3 string The separator (default: " ")
# @exitcode 0 Always succeeds
# @example
#   shlib::str_split result "a,b,c" ","
#   # result is now (a b c)
shlib::str_split() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local _shlib_str="$2"
    local _shlib_sep="${3- }"

    # Initialize array as empty
    _shlib_ref=()

    # Handle empty string
    [[ -z "$_shlib_str" ]] && return 0

    # Handle empty separator - split into characters
    if [[ -z "$_shlib_sep" ]]; then
        local _shlib_i
        for ((_shlib_i = 0; _shlib_i < ${#_shlib_str}; _shlib_i++)); do
            _shlib_ref+=("${_shlib_str:_shlib_i:1}")
        done
        return 0
    fi

    # Split string by separator
    local _shlib_remaining="$_shlib_str"
    local _shlib_part

    while true; do
        if [[ "$_shlib_remaining" == *"$_shlib_sep"* ]]; then
            _shlib_part="${_shlib_remaining%%"$_shlib_sep"*}"
            _shlib_ref+=("$_shlib_part")
            _shlib_remaining="${_shlib_remaining#*"$_shlib_sep"}"
        else
            # Last part (or only part if no separator found)
            _shlib_ref+=("$_shlib_remaining")
            break
        fi
    done

    return 0
}
