# @description Remove all entries from an associative array
# @arg $1 string The name of the associative array variable (without $)
# @exitcode 0 Always succeeds
# @example
#   declare -A config
#   config[host]="localhost"
#   config[port]="8080"
#   shlib::kv_clear config
shlib::kv_clear() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    _shlib_ref=()
}
