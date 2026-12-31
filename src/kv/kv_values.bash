# @description Get all values from an associative array into a regular array
# @arg $1 string The name of the destination array variable (without $)
# @arg $2 string The name of the associative array variable (without $)
# @exitcode 0 Always succeeds
# @example
#   declare -A config
#   config[host]="localhost"
#   config[port]="8080"
#   shlib::kv_values values config
#   # values is now an array of: localhost 8080 (order may vary)
shlib::kv_values() {
    # shellcheck disable=SC2178
    local -n _shlib_dest="$1"
    # shellcheck disable=SC2178
    local -n _shlib_src="$2"
    _shlib_dest=("${_shlib_src[@]}")
}
