# @description Check if a path is a regular file
# @arg $1 string The path to check
# @exitcode 0 Path is a regular file
# @exitcode 1 Path is not a regular file
# @example
#   shlib::path_is_file "/etc/passwd" && echo "is a file"
shlib::path_is_file() {
    [[ -f "$1" ]]
}
