# @description Check if a string is a valid integer
# @arg $1 string The string to check
# @exitcode 0 String is a valid integer
# @exitcode 1 String is not a valid integer
# @example
#   shlib::str_is_integer "42" && echo "valid"
#   shlib::str_is_integer "3.14" || echo "not an integer"
shlib::str_is_integer() {
    [[ "$1" =~ ^-?[0-9]+$ ]]
}
