# @description Set a key-value pair in an associative array
# @arg $1 string The name of the associative array variable (without $)
# @arg $2 string The key to set
# @arg $3 string The value to set
# @exitcode 0 Always succeeds
# @example
#   declare -A config
#   shlib::kv_set config "host" "localhost"
shlib::kv_set() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local _shlib_key="$2"
    local _shlib_value="$3"
    _shlib_ref["$_shlib_key"]="$_shlib_value"
}
