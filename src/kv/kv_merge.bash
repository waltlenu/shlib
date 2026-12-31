# @description Merge multiple associative arrays (later arrays override earlier)
# @arg $1 string The name of the destination associative array (without $)
# @arg $@ string Names of source associative arrays to merge (without $)
# @exitcode 0 On success
# @example
#   declare -A defaults
#   defaults[host]="localhost"
#   defaults[port]="80"
#   declare -A overrides
#   overrides[port]="8080"
#   declare -A result
#   shlib::kv_merge result defaults overrides
#   # result is now: host=localhost port=8080
shlib::kv_merge() {
    # shellcheck disable=SC2178
    local -n _shlib_dest="$1"
    shift

    # Merge into a temporary map first so dest may safely alias a source
    local -A _shlib_merged=()
    local _shlib_src_name _shlib_key
    for _shlib_src_name in "$@"; do
        local -n _shlib_src="$_shlib_src_name"
        for _shlib_key in "${!_shlib_src[@]}"; do
            _shlib_merged["$_shlib_key"]="${_shlib_src[$_shlib_key]}"
        done
    done
    _shlib_dest=()
    for _shlib_key in "${!_shlib_merged[@]}"; do
        _shlib_dest["$_shlib_key"]="${_shlib_merged[$_shlib_key]}"
    done
}
