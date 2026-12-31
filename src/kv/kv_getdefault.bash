# @description Get a value by key with a fallback default
# @arg $1 string The name of the associative array variable (without $)
# @arg $2 string The key to look up
# @arg $3 string The default value if key not found
# @stdout The value associated with the key, or default if not found
# @exitcode 0 Always succeeds
# @example
#   declare -A config
#   shlib::kv_getdefault config "port" "8080"  # outputs: 8080
shlib::kv_getdefault() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local _shlib_key="$2"
    local _shlib_default="$3"
    if [[ -n "${_shlib_ref[$_shlib_key]+exists}" ]]; then
        printf '%s\n' "${_shlib_ref[$_shlib_key]}"
    else
        printf '%s\n' "$_shlib_default"
    fi
}
