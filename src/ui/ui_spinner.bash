# @description Run a command with a spinner animation
# @arg $1 string The message to display next to the spinner
# @arg $@ string The command and its arguments to run
# @stdout Command output (the spinner animation goes to stderr)
# @stderr Spinner animation and message while running
# @exitcode * The executed command's exit code; 1 if arguments are invalid
# @example
#   shlib::ui_spinner "Installing packages" apt-get install -y curl
#   shlib::ui_spinner "Building project" make -j4
shlib::ui_spinner() {
    if [[ $# -lt 2 ]]; then
        printf 'usage: shlib::ui_spinner <message> <command> [args...]\n' >&2
        return 1
    fi
    local message="$1"
    shift
    local -a spin_chars=('⠋' '⠙' '⠹' '⠸' '⠼' '⠴' '⠦' '⠧' '⠇' '⠏')
    local spin_idx=0
    local cmd_pid
    local exit_code

    # Run command in background
    "$@" &
    cmd_pid=$!

    # Hide cursor (on stderr, so command stdout stays clean)
    printf '\033[?25l' >&2

    # Restore the cursor and stop the command if interrupted
    trap 'printf "\033[?25h" >&2; kill "$cmd_pid" 2>/dev/null' INT TERM

    # Spinner loop
    while kill -0 "$cmd_pid" 2>/dev/null; do
        printf '\r%s %s' "${spin_chars[$spin_idx]}" "$message" >&2
        spin_idx=$(((spin_idx + 1) % ${#spin_chars[@]}))
        sleep 0.1 2>/dev/null || sleep 1
    done

    # Wait for command and get exit code; condition context keeps the
    # library's set -e from aborting before the cursor is restored
    if wait "$cmd_pid"; then
        exit_code=0
    else
        exit_code=$?
    fi

    trap - INT TERM

    # Clear spinner line and show cursor
    printf '\r\033[K\033[?25h' >&2

    return $exit_code
}
