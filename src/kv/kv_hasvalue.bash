# @description Check if a value exists in an associative array
# @arg $1 string The name of the associative array variable (without $)
# @arg $2 string The value to search for
# @exitcode 0 Value exists
# @exitcode 1 Value does not exist
# @example
#   declare -A config
#   config[host]="localhost"
#   shlib::kv_hasvalue config "localhost" && echo "found"
shlib::kv_hasvalue() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local _shlib_search_value="$2"
    local _shlib_key
    for _shlib_key in "${!_shlib_ref[@]}"; do
        if [[ "${_shlib_ref[$_shlib_key]}" == "$_shlib_search_value" ]]; then
            return 0
        fi
    done
    return 1
}
