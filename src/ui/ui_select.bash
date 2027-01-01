# @description Display a numbered menu and store the user's selection
# @arg $1 string The name of the variable to store the selected index (without $)
# @arg $@ string The menu options
# @stdout The menu is displayed, user selection is stored in the named variable
# @exitcode 0 On success
# @exitcode 1 On invalid input or empty options
# @example
#   shlib::ui_select choice "Apple" "Banana" "Cherry"
#   echo "You selected index: $choice"
shlib::ui_select() {
    # shellcheck disable=SC2178
    local -n _shlib_result="$1"
    shift
    local -a _shlib_options=("$@")
    local _shlib_choice
    local _shlib_i

    if [[ ${#_shlib_options[@]} -eq 0 ]]; then
        printf 'error: no options provided\n' >&2
        return 1
    fi

    printf 'Please select an option:\n' >&2
    for ((_shlib_i = 0; _shlib_i < ${#_shlib_options[@]}; _shlib_i++)); do
        printf '  %d) %s\n' "$((_shlib_i + 1))" "${_shlib_options[_shlib_i]}" >&2
    done
    printf 'Enter choice [1-%d]: ' "${#_shlib_options[@]}" >&2

    read -r _shlib_choice

    if [[ ! "$_shlib_choice" =~ ^[0-9]+$ ]] || [[ "$_shlib_choice" -lt 1 ]] || [[ "$_shlib_choice" -gt ${#_shlib_options[@]} ]]; then
        printf 'error: invalid selection\n' >&2
        return 1
    fi

    # Store 0-indexed result
    _shlib_result=$((_shlib_choice - 1))
    return 0
}
