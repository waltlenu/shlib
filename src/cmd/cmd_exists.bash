# @description Check if a command exists in PATH
# @arg $1 string The command name to check
# @exitcode 0 Command exists
# @exitcode 1 Command not found or no argument given
# @example
#   shlib::cmd_exists git
shlib::cmd_exists() {
    if [[ $# -eq 0 ]]; then
        return 1
    fi
    command -v "$1" >/dev/null 2>&1
}
