# @description Repeat a string N times
# @arg $1 string The string to repeat
# @arg $2 int The number of times to repeat (default: 1)
# @stdout The repeated string
# @exitcode 0 On success
# @exitcode 1 Invalid count (non-integer)
# @example
#   shlib::str_repeat "ab" 3  # outputs "ababab"
#   shlib::str_repeat "-" 10  # outputs "----------"
shlib::str_repeat() {
    local _shlib_str="$1"
    local _shlib_count="${2:-1}"
    if ! [[ "$_shlib_count" =~ ^-?[0-9]+$ ]]; then
        return 1
    fi
    # Normalize the sign and leading zeros so arithmetic never treats
    # them as octal
    local _shlib_neg=0
    [[ "$_shlib_count" == -* ]] && _shlib_neg=1
    _shlib_count="${_shlib_count#-}"
    _shlib_count=$((10#$_shlib_count))
    [[ $_shlib_neg -eq 1 ]] && _shlib_count=$((-_shlib_count))

    # Build the result by doubling: O(log n) string copies instead of
    # one concatenation per repetition
    local _shlib_result="" _shlib_block="$_shlib_str"
    while ((_shlib_count > 0)); do
        if ((_shlib_count & 1)); then
            _shlib_result="${_shlib_result}${_shlib_block}"
        fi
        _shlib_block="${_shlib_block}${_shlib_block}"
        _shlib_count=$((_shlib_count >> 1))
    done
    printf '%s\n' "$_shlib_result"
}
