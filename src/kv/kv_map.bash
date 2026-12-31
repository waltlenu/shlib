# @description Apply a transformation command to all values
# @arg $1 string The name of the associative array variable (without $)
# @arg $2 string The command to apply (receives value via stdin, outputs to stdout; trailing newlines in the output are stripped)
# @exitcode 0 On success
# @exitcode 1 Transform command failed
# @example
#   declare -A data
#   data[name]="hello"
#   data[greeting]="world"
#   shlib::kv_map data 'tr a-z A-Z'
#   # data is now: name=HELLO greeting=WORLD
shlib::kv_map() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local _shlib_cmd="$2"
    local _shlib_key _shlib_value _shlib_new_value
    for _shlib_key in "${!_shlib_ref[@]}"; do
        _shlib_value="${_shlib_ref[$_shlib_key]}"
        # Command substitution strips trailing newlines from the
        # transform output (documented limitation); a failing transform
        # aborts the map with exit code 1 instead of aborting the caller.
        if ! _shlib_new_value=$(eval "$_shlib_cmd" <<<"$_shlib_value"); then
            return 1
        fi
        _shlib_ref["$_shlib_key"]="$_shlib_new_value"
    done
}
