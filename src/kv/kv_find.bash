# @description Find all keys with a specific value
# @arg $1 string The name of the destination array variable (without $)
# @arg $2 string The name of the associative array variable (without $)
# @arg $3 string The value to search for
# @exitcode 0 On success
# @exitcode 1 Destination array aliases the source map
# @example
#   declare -A roles
#   roles[alice]="admin"
#   roles[bob]="user"
#   roles[carol]="admin"
#   shlib::kv_find admins roles "admin"
#   # admins is now: alice carol (order may vary)
shlib::kv_find() {
    # shellcheck disable=SC2178
    local -n _shlib_dest="$1"
    # shellcheck disable=SC2178
    local -n _shlib_src="$2"
    local _shlib_search_value="$3"
    local _shlib_key

    if [[ "$1" == "$2" ]]; then
        return 1
    fi

    _shlib_dest=()
    for _shlib_key in "${!_shlib_src[@]}"; do
        if [[ "${_shlib_src[$_shlib_key]}" == "$_shlib_search_value" ]]; then
            _shlib_dest+=("$_shlib_key")
        fi
    done
}
