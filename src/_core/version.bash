# @description Print the library version
# @stdout The version string
# @exitcode 0 On success
# @example
#   shlib::version  # prints e.g. 0.6.5
shlib::version() {
    printf '%s\n' "${SHLIB_VERSION}"
}
