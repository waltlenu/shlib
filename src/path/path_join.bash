# @description Join path components with a slash
# @arg $@ string Path components to join
# @stdout The joined path
# @exitcode 0 On success
# @example
#   shlib::path_join "/usr" "local" "bin"
#   # outputs: /usr/local/bin
#   shlib::path_join "a" "b" "c"
#   # outputs: a/b/c
shlib::path_join() {
    local _shlib_result=""
    local _shlib_component

    for _shlib_component in "$@"; do
        if [[ -z "$_shlib_result" ]]; then
            _shlib_result="$_shlib_component"
        elif [[ "$_shlib_result" == */ ]]; then
            _shlib_result="${_shlib_result}${_shlib_component#/}"
        else
            _shlib_result="${_shlib_result}/${_shlib_component#/}"
        fi
    done

    printf '%s' "$_shlib_result"
}
