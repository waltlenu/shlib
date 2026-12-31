# @description Check if timestamp A is after timestamp B
# @arg $1 int First Unix timestamp
# @arg $2 int Second Unix timestamp
# @exitcode 0 ts1 > ts2
# @exitcode 1 ts1 <= ts2
# @exitcode 2 Invalid input (missing or non-integer arguments)
# @example
#   shlib::time_isafter 1704153600 1704067200 && echo "later"
shlib::time_isafter() {
    if [[ $# -ne 2 ]] || ! [[ "$1" =~ ^-?(0|[1-9][0-9]*)$ && "$2" =~ ^-?(0|[1-9][0-9]*)$ ]]; then
        return 2
    fi
    [[ "$1" -gt "$2" ]]
}
