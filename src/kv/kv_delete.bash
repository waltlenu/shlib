# @description Delete a key from an associative array
# @arg $1 string The name of the associative array variable (without $)
# @arg $2 string The key to delete
# @exitcode 0 Always succeeds
# @example
#   declare -A config
#   config[host]="localhost"
#   shlib::kv_delete config "host"
shlib::kv_delete() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local _shlib_key="$2"
    unset "_shlib_ref[$_shlib_key]"
}
