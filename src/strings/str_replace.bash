# @description Replace occurrences of a pattern in a string
# @arg $1 string The input string
# @arg $2 string The pattern to search for
# @arg $3 string The replacement string
# @arg $4 string Optional: "first" to replace only first occurrence (default: all)
# @stdout The string with replacements applied
# @exitcode 0 On success
# @example
#   shlib::str_replace "hello world" "world" "bash"
#   # outputs: hello bash
#   shlib::str_replace "a,b,c" "," ";" "first"
#   # outputs: a;b,c
shlib::str_replace() {
    local _shlib_str="$1"
    local _shlib_pattern="$2"
    local _shlib_repl="$3"
    local _shlib_mode="${4-all}"

    if [[ "$_shlib_mode" == "first" ]]; then
        printf '%s' "${_shlib_str/"$_shlib_pattern"/$_shlib_repl}"
    else
        printf '%s' "${_shlib_str//"$_shlib_pattern"/$_shlib_repl}"
    fi
}
