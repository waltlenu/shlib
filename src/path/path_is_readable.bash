# @description Check if a path is readable
# @arg $1 string The path to check
# @exitcode 0 Path is readable
# @exitcode 1 Path is not readable
# @example
#   shlib::path_is_readable "/etc/passwd" && echo "readable"
shlib::path_is_readable() {
    [[ -r "$1" ]]
}
