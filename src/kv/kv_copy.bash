# @description Copy an associative array to another
# @arg $1 string The name of the destination associative array (without $)
# @arg $2 string The name of the source associative array (without $)
# @exitcode 0 On success
# @example
#   declare -A original
#   original[host]="localhost"
#   declare -A copy
#   shlib::kv_copy copy original
shlib::kv_copy() {
    # shellcheck disable=SC2178
    local -n _shlib_dest="$1"
    # shellcheck disable=SC2178
    local -n _shlib_src="$2"
    local _shlib_key

    if [[ "$1" == "$2" ]]; then
        return 0 # Copying a map onto itself is a no-op
    fi

    _shlib_dest=()
    for _shlib_key in "${!_shlib_src[@]}"; do
        _shlib_dest["$_shlib_key"]="${_shlib_src[$_shlib_key]}"
    done
}
