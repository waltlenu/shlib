# @description Check if a path is writable
# @arg $1 string The path to check
# @exitcode 0 Path is writable
# @exitcode 1 Path is not writable
# @example
#   shlib::path_is_writable "/tmp" && echo "writable"
shlib::path_is_writable() {
    [[ -w "$1" ]]
}
