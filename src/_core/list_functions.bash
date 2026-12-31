# @description List all shlib functions
# @stdout One function name per line, sorted alphabetically
# @exitcode 0 On success
# @example
#   shlib::list_functions | grep arr_len
#   # outputs: shlib::arr_len
shlib::list_functions() {
    compgen -A function 'shlib::' | sort
}
