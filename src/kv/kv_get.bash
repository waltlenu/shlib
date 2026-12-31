# @description Get a value by key from an associative array
# @arg $1 string The name of the associative array variable (without $)
# @arg $2 string The key to look up
# @stdout The value associated with the key
# @exitcode 0 Key exists
# @exitcode 1 Key not found
# @example
#   declare -A config
#   config[host]="localhost"
#   shlib::kv_get config "host"  # outputs: localhost
shlib::kv_get() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local _shlib_key="$2"
    if [[ -n "${_shlib_ref[$_shlib_key]+exists}" ]]; then
        printf '%s\n' "${_shlib_ref[$_shlib_key]}"
        return 0
    fi
    return 1
}
