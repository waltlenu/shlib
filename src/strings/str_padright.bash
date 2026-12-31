# @description Pad a string on the right to a specified length
# @arg $1 string The string to pad
# @arg $2 int The desired total length
# @arg $3 string The padding string (default: space), truncated to fit
# @stdout The padded string
# @exitcode 0 On success
# @exitcode 1 Invalid length (non-integer or negative)
# @example
#   shlib::str_padright "hi" 5 "-"  # outputs "hi---"
shlib::str_padright() {
    local _shlib_str="$1"
    local _shlib_len="$2"
    local _shlib_pad="${3:- }"
    if ! [[ "$_shlib_len" =~ ^[0-9]+$ ]]; then
        return 1
    fi
    _shlib_len=$((10#$_shlib_len))
    local _shlib_needed=$((_shlib_len - ${#_shlib_str}))
    if ((_shlib_needed <= 0)); then
        printf '%s\n' "$_shlib_str"
        return 0
    fi
    # Build the padding by doubling, then truncate to the exact width
    # so multi-character pads never overshoot the desired length
    local _shlib_padding="$_shlib_pad"
    while ((${#_shlib_padding} < _shlib_needed)); do
        _shlib_padding="${_shlib_padding}${_shlib_padding}"
    done
    _shlib_padding="${_shlib_padding:0:_shlib_needed}"
    printf '%s%s\n' "$_shlib_str" "$_shlib_padding"
}
