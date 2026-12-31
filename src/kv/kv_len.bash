# @description Get the count of entries in an associative array
# @arg $1 string The name of the associative array variable (without $)
# @stdout The number of key-value pairs
# @exitcode 0 Always succeeds
# @example
#   declare -A config
#   config[host]="localhost"
#   config[port]="8080"
#   shlib::kv_len config  # outputs: 2
shlib::kv_len() {
    # declare -p prints no "=" for declared-but-unset variables; treat
    # those (and never-declared names) as empty maps
    if [[ $(declare -p "$1" 2>/dev/null) != *"="* ]]; then
        echo 0
        return 0
    fi
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    echo "${#_shlib_ref[@]}"
}
