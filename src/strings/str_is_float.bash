# @description Check if a string is a valid float number
# @arg $1 string The string to check
# @exitcode 0 String is a valid float
# @exitcode 1 String is not a valid float
# @example
#   shlib::str_is_float "3.14" && echo "valid"
#   shlib::str_is_float "42" && echo "also valid (integer)"
shlib::str_is_float() {
    [[ "$1" =~ ^-?[0-9]*\.?[0-9]+$ ]] || [[ "$1" =~ ^-?[0-9]+$ ]]
}
