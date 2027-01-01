# @description Convert a path to an absolute path starting from /
# @arg $1 string The path to make absolute
# @stdout The absolute path (relative paths are prefixed with $PWD)
# @exitcode 0 On success
# @example
#   shlib::path_absolute "foo/bar"
#   # outputs: /current/working/dir/foo/bar
#   shlib::path_absolute "/already/absolute"
#   # outputs: /already/absolute
#   shlib::path_absolute "../up"
#   # outputs: /parent/dir/up
shlib::path_absolute() {
    local _shlib_path="$1"

    if [[ "$_shlib_path" == /* ]]; then
        # Already absolute, just normalize
        shlib::path_normalize "$_shlib_path"
    else
        # Relative path: prepend PWD and normalize
        shlib::path_normalize "$PWD/$_shlib_path"
    fi
}
