# @description Get the count of entries in an associative array
# @arg $1 string The name of the associative array variable (without $)
# @stdout The number of key-value pairs
# @exitcode 0 On success
# @example
#   declare -A config
#   config[host]="localhost"
#   config[port]="8080"
#   shlib::kv_len config  # outputs: 2
shlib::kv_len() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    # -v covers maps with values; the declare -p fallback (which prints
    # no "=" for declared-but-unset names) covers empty and unset maps.
    # The subshell only runs on that rare fallback path.
    if [[ -v $1 || $(declare -p "$1" 2>/dev/null) == *"="* ]]; then
        printf '%s\n' "${#_shlib_ref[@]}"
        return 0
    fi
    printf '0\n'
}
