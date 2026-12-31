# @description List all shlib global variables
# @stdout One variable name per line, sorted alphabetically
# @exitcode 0 On success
# @example
#   shlib::list_variables | grep SHLIB_VERSION
#   # outputs: SHLIB_VERSION
shlib::list_variables() {
    compgen -v SHLIB_ | sort
}
