# @description Check if a path is a directory
# @arg $1 string The path to check
# @exitcode 0 Path is a directory
# @exitcode 1 Path is not a directory
# @example
#   shlib::path_is_dir "/home" && echo "is a directory"
shlib::path_is_dir() {
    [[ -d "$1" ]]
}
