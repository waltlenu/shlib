# @description Print key-value pairs on one line with separators
# @arg $1 string The name of the associative array variable (without $)
# @arg $2 string Key-value separator (default: "=")
# @arg $3 string Pair separator (default: " ")
# @stdout Key-value pairs joined by separators
# @exitcode 0 Always succeeds
# @example
#   declare -A config
#   config[host]="localhost"
#   config[port]="8080"
#   shlib::kv_print config           # outputs: host=localhost port=8080
#   shlib::kv_print config ":" ", "  # outputs: host:localhost, port:8080
shlib::kv_print() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local _shlib_kv_sep="${2:-=}"
    local _shlib_pair_sep="${3:- }"
    local _shlib_key _shlib_first=1 _shlib_output=""
    for _shlib_key in "${!_shlib_ref[@]}"; do
        if [[ $_shlib_first -eq 1 ]]; then
            _shlib_output="${_shlib_key}${_shlib_kv_sep}${_shlib_ref[$_shlib_key]}"
            _shlib_first=0
        else
            _shlib_output="${_shlib_output}${_shlib_pair_sep}${_shlib_key}${_shlib_kv_sep}${_shlib_ref[$_shlib_key]}"
        fi
    done
    [[ $_shlib_first -eq 1 ]] && return 0
    printf '%s\n' "$_shlib_output"
}
