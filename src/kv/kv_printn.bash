# @description Print key-value pairs one per line
# @arg $1 string The name of the associative array variable (without $)
# @arg $2 string Key-value separator (default: "=")
# @stdout Each key-value pair on its own line
# @exitcode 0 Always succeeds
# @example
#   declare -A config
#   config[host]="localhost"
#   config[port]="8080"
#   shlib::kv_printn config
#   # outputs:
#   # host=localhost
#   # port=8080
shlib::kv_printn() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local _shlib_kv_sep="${2:-=}"
    local _shlib_key
    for _shlib_key in "${!_shlib_ref[@]}"; do
        printf '%s%s%s\n' "$_shlib_key" "$_shlib_kv_sep" "${_shlib_ref[$_shlib_key]}"
    done
}
