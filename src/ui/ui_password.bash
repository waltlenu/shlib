# @description Prompt for a password silently and store it in a variable
# @arg $1 string The name of the variable to store the password (without $)
# @arg $2 string Optional: the prompt message (default: "Password: ")
# @stdout Nothing (password is read silently)
# @exitcode 0 On success
# @example
#   shlib::ui_password mypassword "Enter password: "
#   echo "Password stored in \$mypassword"
shlib::ui_password() {
    # shellcheck disable=SC2178
    local -n _shlib_result="$1"
    local _shlib_prompt="${2:-Password: }"

    read -r -s -p "$_shlib_prompt" _shlib_result
    printf '\n' >&2
    return 0
}
