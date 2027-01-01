# @description Percent-encode a string for use in URLs
# @arg $1 string The string to encode
# @stdout The percent-encoded string (UTF-8 bytes percent-encoded)
# @exitcode 0 On success
# @example
#   shlib::str_urlencode "hello world"
#   # outputs: hello%20world
#   shlib::str_urlencode "a&b=c"
#   # outputs: a%26b%3Dc
shlib::str_urlencode() {
    local _shlib_str="$1"
    local _shlib_encoded=""
    local _shlib_c
    local _shlib_i
    local _shlib_ord
    local _shlib_len

    # Iterate over bytes (LC_ALL=C makes bash treat string as byte array)
    local LC_ALL=C
    _shlib_len=${#_shlib_str}

    for ((_shlib_i = 0; _shlib_i < _shlib_len; _shlib_i++)); do
        _shlib_c="${_shlib_str:_shlib_i:1}"
        case "$_shlib_c" in
            [a-zA-Z0-9.~_-])
                _shlib_encoded+="$_shlib_c"
                ;;
            *)
                printf -v _shlib_ord '%d' "'$_shlib_c"
                printf -v _shlib_c '%%%02X' "$_shlib_ord"
                _shlib_encoded+="$_shlib_c"
                ;;
        esac
    done

    printf '%s' "$_shlib_encoded"
}
