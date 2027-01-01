# @description Escape a string for safe embedding in JSON
# @arg $1 string The string to escape
# @stdout The JSON-escaped string
# @exitcode 0 On success
# @example
#   shlib::str_json_escape 'say "hello"'
#   # outputs: say \"hello\"
shlib::str_json_escape() {
    local _shlib_str="$1"
    # Escape backslash first (must be done before other escapes)
    _shlib_str="${_shlib_str//\\/\\\\}"
    # Escape double quote
    _shlib_str="${_shlib_str//\"/\\\"}"
    # Escape control characters using $'...' ANSI-C quoting
    local _shlib_nl=$'\n'
    local _shlib_tab=$'\t'
    local _shlib_cr=$'\r'
    local _shlib_bs=$'\b'
    local _shlib_ff=$'\f'
    _shlib_str="${_shlib_str//$_shlib_nl/\\n}"
    _shlib_str="${_shlib_str//$_shlib_tab/\\t}"
    _shlib_str="${_shlib_str//$_shlib_cr/\\r}"
    _shlib_str="${_shlib_str//$_shlib_bs/\\b}"
    _shlib_str="${_shlib_str//$_shlib_ff/\\f}"
    printf '%s' "$_shlib_str"
}
