#!/usr/bin/env bash
# shellcheck disable=SC1087

########################################################################
#                                                                      #
#  shlib - A library of reusable Bash shell functions                  #
#                                                                      #
#  Usage: source /path/to/shlib/shlib.bash                             #
#  License: MIT                                                        #
#                                                                      #
########################################################################

#######################################
# Global (minimal) logic
#######################################

# Prevent double-sourcing
[[ -n "${SHLIB_LOADED:-}" ]] && return 0

# Require bash version 4.4 or higher (namerefs need 4.3+, mapfile -d '' 4.4)
if [[ "${BASH_VERSINFO[0]}" -lt 4 || ("${BASH_VERSINFO[0]}" -eq 4 && "${BASH_VERSINFO[1]}" -lt 4) ]]; then
    echo "shlib: requires bash version 4.4 or higher (found ${BASH_VERSION})" >&2
    return 1
fi

readonly SHLIB_LOADED=1

# Enable strict mode (can be disabled by the caller if needed)
set -euo pipefail

# Library version
readonly SHLIB_VERSION="0.0.0-dev"

# Detect library directory
# shellcheck disable=SC2034,SC2155
readonly SHLIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

#######################################
# Global variables
#######################################

# 16 standard color names (8 normal + 8 bright)
SHLIB_ANSI_COLORNAMES=(
    "Black" "Red" "Green" "Yellow" "Blue" "Magenta" "Cyan" "White"
    "Bright Black" "Bright Red" "Bright Green" "Bright Yellow"
    "Bright Blue" "Bright Magenta" "Bright Cyan" "Bright White"
)
readonly SHLIB_ANSI_COLORNAMES

# Foreground color codes (30-37 normal, 90-97 bright)
SHLIB_ANSI_FGCODES=(30 31 32 33 34 35 36 37 90 91 92 93 94 95 96 97)
readonly SHLIB_ANSI_FGCODES

# Background color codes (40-47 normal, 100-107 bright)
SHLIB_ANSI_BGCODES=(40 41 42 43 44 45 46 47 100 101 102 103 104 105 106 107)
readonly SHLIB_ANSI_BGCODES

# Text style codes
SHLIB_ANSI_STYLECODES=(0 1 2 3 4 5 7 8 9)
readonly SHLIB_ANSI_STYLECODES

# Text style names
SHLIB_ANSI_STYLENAMES=(
    "Normal" "Bold" "Dim" "Italic" "Underline"
    "Blink" "Reverse" "Hidden" "Strikethrough"
)
readonly SHLIB_ANSI_STYLENAMES

#######################################
# _core
#######################################

# @description List all shlib functions
# @stdout One function name per line, sorted alphabetically
# @exitcode 0 On success
# @example
#   shlib::list_functions | grep arr_len
#   # outputs: shlib::arr_len
shlib::list_functions() {
    compgen -A function 'shlib::' | sort
}

# @description List all shlib global variables
# @stdout One variable name per line, sorted alphabetically
# @exitcode 0 On success
# @example
#   shlib::list_variables | grep SHLIB_VERSION
#   # outputs: SHLIB_VERSION
shlib::list_variables() {
    compgen -v SHLIB_ | sort
}

# @description Print the library version
# @stdout The version string
# @exitcode 0 On success
# @example
#   shlib::version  # prints e.g. 0.6.5
shlib::version() {
    printf '%s\n' "${SHLIB_VERSION}"
}

#######################################
# arrays
#######################################

# @description Append one or more elements to an array
# @arg $1 string The name of the array variable (without $)
# @arg $@ string Elements to append
# @exitcode 0 On success
# @example
#   my_array=(a b)
#   shlib::arr_append my_array c d
#   # my_array is now (a b c d)
shlib::arr_append() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    shift
    _shlib_ref+=("$@")
}

# @description Delete an element from an array by index
# @arg $1 string The name of the array variable (without $)
# @arg $2 int The index to delete
# @exitcode 0 On success
# @exitcode 1 Invalid index (negative, non-integer, or out of range)
# @example
#   my_array=(a b c d)
#   shlib::arr_delete my_array 1
#   # my_array is now (a c d)
shlib::arr_delete() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local _shlib_index="$2"
    # Index must be a non-negative integer within the array; normalize
    # leading zeros so arithmetic never treats them as octal
    if ! [[ "$_shlib_index" =~ ^[0-9]+$ ]]; then
        return 1
    fi
    _shlib_index=$((10#$_shlib_index))
    local _shlib_len=${#_shlib_ref[@]}
    ((_shlib_index < _shlib_len)) || return 1
    unset "_shlib_ref[$_shlib_index]"
    _shlib_ref=("${_shlib_ref[@]}")
}

# @description Insert an element at a specific index in an array
# @arg $1 string The name of the array variable (without $)
# @arg $2 int The index at which to insert
# @arg $3 string The element to insert
# @exitcode 0 On success
# @exitcode 1 Invalid index (non-integer)
# @example
#   my_array=(a b c d)
#   shlib::arr_insert my_array 2 "X"
#   # my_array is now (a b X c d)
shlib::arr_insert() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local _shlib_index="$2"
    local _shlib_element="$3"
    local -a _shlib_out=()
    local _shlib_len _shlib_idx

    # Index must be an integer; negative values are clamped below.
    # Normalize leading zeros so arithmetic never treats them as octal.
    if ! [[ "$_shlib_index" =~ ^-?[0-9]+$ ]]; then
        return 1
    fi
    local _shlib_neg=0
    [[ "$_shlib_index" == -* ]] && _shlib_neg=1
    _shlib_index="${_shlib_index#-}"
    _shlib_index=$((10#$_shlib_index))
    [[ $_shlib_neg -eq 1 ]] && _shlib_index=$((-_shlib_index))

    _shlib_len=${#_shlib_ref[@]}

    # Clamp index to valid range
    [[ $_shlib_index -lt 0 ]] && _shlib_index=0
    [[ $_shlib_index -gt $_shlib_len ]] && _shlib_index=$_shlib_len

    # Build new array with element inserted
    for ((_shlib_idx = 0; _shlib_idx < _shlib_index; _shlib_idx++)); do
        _shlib_out+=("${_shlib_ref[_shlib_idx]}")
    done

    _shlib_out+=("$_shlib_element")

    for ((_shlib_idx = _shlib_index; _shlib_idx < _shlib_len; _shlib_idx++)); do
        _shlib_out+=("${_shlib_ref[_shlib_idx]}")
    done

    _shlib_ref=("${_shlib_out[@]}")
}

# @description Join array elements into a single string with a separator
# @arg $1 string The name of the array variable (without $)
# @arg $2 string The separator to join with (default: " ")
# @stdout The joined string
# @exitcode 0 On success
# @example
#   my_array=(a b c)
#   shlib::arr_join my_array ","
#   # outputs: a,b,c
shlib::arr_join() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local _shlib_sep="${2- }"
    local _shlib_result=""
    local _shlib_first=1
    local _shlib_item

    for _shlib_item in "${_shlib_ref[@]}"; do
        if [[ $_shlib_first -eq 1 ]]; then
            _shlib_result="$_shlib_item"
            _shlib_first=0
        else
            _shlib_result="${_shlib_result}${_shlib_sep}${_shlib_item}"
        fi
    done

    printf '%s' "$_shlib_result"
}

# @description Get the number of elements in an array
# @arg $1 string The name of the array variable (without $)
# @stdout The number of elements in the array
# @exitcode 0 On success
# @example
#   my_array=(a b c d e)
#   shlib::arr_len my_array  # outputs 5
shlib::arr_len() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    # -v covers arrays with element 0 set; the declare -p fallback (which
    # prints no "=" for declared-but-unset names) covers empty, sparse and
    # unset arrays. The subshell only runs on that rare fallback path.
    if [[ -v $1 || $(declare -p "$1" 2>/dev/null) == *"="* ]]; then
        printf '%s\n' "${#_shlib_ref[@]}"
        return 0
    fi
    printf '0\n'
}

# @description Merge multiple arrays into a destination array
# @arg $1 string The name of the destination array variable (without $)
# @arg $@ string Names of source arrays to merge (without $)
# @exitcode 0 On success
# @example
#   arr1=(a b)
#   arr2=(c d)
#   arr3=(e f)
#   shlib::arr_merge result arr1 arr2 arr3
#   # result is now (a b c d e f)
shlib::arr_merge() {
    # shellcheck disable=SC2178
    local -n _shlib_dest="$1"
    shift

    # Initialize destination as empty
    _shlib_dest=()

    local _shlib_src_name
    for _shlib_src_name in "$@"; do
        local -n _shlib_src="$_shlib_src_name"
        _shlib_dest+=("${_shlib_src[@]}")
    done
}

# @description Remove the last element from an array
# @arg $1 string The name of the array variable (without $)
# @exitcode 0 On success
# @example
#   my_array=(a b c d)
#   shlib::arr_pop my_array
#   # my_array is now (a b c)
shlib::arr_pop() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local _shlib_len=${#_shlib_ref[@]}
    [[ $_shlib_len -eq 0 ]] && return 0
    unset "_shlib_ref[$((_shlib_len - 1))]"
}

# @description Print array elements one per line
# @arg $1 string The name of the array variable (without $)
# @stdout Each array element on its own line
# @exitcode 0 On success
# @example
#   my_array=(a b c)
#   shlib::arr_print my_array
#   # outputs:
#   # a
#   # b
#   # c
shlib::arr_print() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    [[ ${#_shlib_ref[@]} -eq 0 ]] && return 0
    printf '%s\n' "${_shlib_ref[@]}"
}

# @description Print array elements on one line with a separator (no trailing newline)
# @arg $1 string The name of the array variable (without $)
# @arg $2 string The separator (default: " ")
# @stdout Array elements joined by separator, without trailing newline
# @exitcode 0 On success
# @example
#   my_array=(a b c)
#   shlib::arr_printn my_array      # outputs "a b c" (no newline)
#   shlib::arr_printn my_array ","  # outputs "a,b,c" (no newline)
shlib::arr_printn() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local _shlib_sep="${2:- }"
    local _shlib_first=1 _shlib_elem
    for _shlib_elem in "${_shlib_ref[@]}"; do
        if [[ $_shlib_first -eq 1 ]]; then
            _shlib_first=0
        else
            printf '%s' "$_shlib_sep"
        fi
        printf '%s' "$_shlib_elem"
    done
}

# @description Reverse an array in place
# @arg $1 string The name of the array variable (without $)
# @exitcode 0 On success
# @example
#   my_array=(a b c d)
#   shlib::arr_reverse my_array
#   # my_array is now (d c b a)
shlib::arr_reverse() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local -a _shlib_tmp=()
    local _shlib_i _shlib_len=${#_shlib_ref[@]}
    for ((_shlib_i = _shlib_len - 1; _shlib_i >= 0; _shlib_i--)); do
        _shlib_tmp+=("${_shlib_ref[_shlib_i]}")
    done
    _shlib_ref=("${_shlib_tmp[@]}")
}

# @description Sort an array in place (lexicographic order)
# @arg $1 string The name of the array variable (without $)
# @exitcode 0 On success
# @example
#   my_array=(cherry apple banana)
#   shlib::arr_sort my_array
#   # my_array is now (apple banana cherry)
shlib::arr_sort() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    # Pure-bash insertion sort: handles empty elements, glob characters
    # and embedded newlines, and needs no external commands.
    # LC_ALL=C makes [[ < ]] byte-wise, matching the documented
    # lexicographic order regardless of the caller's locale.
    local LC_ALL=C
    local -a _shlib_out=() _shlib_next=()
    local _shlib_elem _shlib_i _shlib_inserted
    for _shlib_elem in "${_shlib_ref[@]}"; do
        _shlib_next=()
        _shlib_inserted=0
        for _shlib_i in "${!_shlib_out[@]}"; do
            if [[ $_shlib_inserted -eq 0 && $_shlib_elem < "${_shlib_out[_shlib_i]}" ]]; then
                _shlib_next+=("$_shlib_elem")
                _shlib_inserted=1
            fi
            _shlib_next+=("${_shlib_out[_shlib_i]}")
        done
        [[ $_shlib_inserted -eq 0 ]] && _shlib_next+=("$_shlib_elem")
        _shlib_out=("${_shlib_next[@]}")
    done
    _shlib_ref=("${_shlib_out[@]}")
}

# @description Remove duplicate elements from an array (keeps first occurrence)
# @arg $1 string The name of the array variable (without $)
# @exitcode 0 On success
# @example
#   my_array=(a b a c b d)
#   shlib::arr_uniq my_array
#   # my_array is now (a b c d)
shlib::arr_uniq() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local -a _shlib_out=()
    local _shlib_len=${#_shlib_ref[@]}
    [[ $_shlib_len -eq 0 ]] && return 0

    local _shlib_idx _shlib_elem _shlib_found _shlib_j
    local _shlib_out_len=0
    for ((_shlib_idx = 0; _shlib_idx < _shlib_len; _shlib_idx++)); do
        _shlib_elem="${_shlib_ref[_shlib_idx]}"
        _shlib_found=0
        for ((_shlib_j = 0; _shlib_j < _shlib_out_len; _shlib_j++)); do
            if [[ "${_shlib_out[_shlib_j]}" == "$_shlib_elem" ]]; then
                _shlib_found=1
                break
            fi
        done
        if [[ $_shlib_found -eq 0 ]]; then
            _shlib_out+=("$_shlib_elem")
            ((++_shlib_out_len))
        fi
    done

    _shlib_ref=("${_shlib_out[@]}")
}

#######################################
# cmd
#######################################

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

# @description Run a command protected by file-based locking
# @arg $1 string Path to the lock file (a .lock directory will be created)
# @arg $2 int Timeout in seconds to acquire lock (0=non-blocking, -1=wait forever)
# @arg $@ string The command and its arguments
# @stdout Command output (if any)
# @stderr Command errors (if any)
# @exitcode 0 Command completed successfully
# @exitcode 1 Failed to acquire lock within timeout, or invalid arguments
# @exitcode * Command's exit code if lock was acquired
# @example
#   shlib::cmd_locked /tmp/myapp 5 ./deploy.sh      # wait up to 5s for lock
#   shlib::cmd_locked /tmp/myapp 0 ./critical.sh    # fail immediately if locked
#   shlib::cmd_locked /tmp/myapp -1 ./process.sh    # wait forever for lock
shlib::cmd_locked() {
    # Requires lockfile, timeout, and at least one command argument
    if [[ $# -lt 3 ]]; then
        return 1
    fi

    local lockfile="$1"
    local timeout="$2"
    shift 2

    # Validate lockfile path
    if [[ -z "$lockfile" ]]; then
        return 1
    fi

    # Validate timeout is an integer (including negative)
    if ! [[ "$timeout" =~ ^-?[0-9]+$ ]]; then
        return 1
    fi

    # Validate command is provided
    if [[ $# -eq 0 ]]; then
        return 1
    fi

    local lockdir="${lockfile}.lock"
    local pidfile="${lockdir}/pid"
    local start_time elapsed exit_code lock_pid

    start_time=$SECONDS

    # Try to acquire lock
    while true; do
        # mkdir is atomic on POSIX systems - portable locking mechanism
        if mkdir "$lockdir" 2>/dev/null; then
            # Got the lock, write our PID for stale detection
            echo "$BASHPID" >"$pidfile"

            # Run command; capture the status in condition context so the
            # library's set -e cannot abort before the lock is released
            if "$@"; then
                exit_code=0
            else
                exit_code=$?
            fi

            # Release lock
            rm -rf "$lockdir"

            return "$exit_code"
        fi

        # Check for stale lock (holding process no longer exists)
        if [[ -f "$pidfile" ]]; then
            lock_pid=$(cat "$pidfile" 2>/dev/null || true)
            if [[ -n "$lock_pid" ]] && ! kill -0 "$lock_pid" 2>/dev/null; then
                # Stale lock, try to remove it and retry
                rm -rf "$lockdir" 2>/dev/null
                continue
            fi
        fi

        # Check timeout
        if [[ $timeout -eq 0 ]]; then
            # Non-blocking mode, fail immediately
            return 1
        elif [[ $timeout -gt 0 ]]; then
            elapsed=$((SECONDS - start_time))
            if [[ $elapsed -ge $timeout ]]; then
                return 1
            fi
        fi
        # timeout -1 means wait forever

        # Wait before retrying (0.1s if available, 1s fallback for older systems)
        sleep 0.1 2>/dev/null || sleep 1
    done
}

# @description Retry a command multiple times with optional delay
# @arg $1 int Maximum number of attempts
# @arg $2 int Delay in seconds between attempts (0 for no delay)
# @arg $@ string The command and its arguments
# @stdout Command output from the successful attempt (if any)
# @stderr Command errors (if any)
# @exitcode 0 Command succeeded within max attempts
# @exitcode 1 All attempts failed, or invalid/missing arguments
# @example
#   shlib::cmd_retry 3 1 curl -f http://example.com   # retry 3 times, 1s delay
#   shlib::cmd_retry 5 0 test -f /path/to/file        # retry 5 times, no delay
shlib::cmd_retry() {
    # Requires max_attempts, delay, and at least one command argument
    if [[ $# -lt 3 ]]; then
        return 1
    fi
    local max_attempts="$1"
    local delay="$2"
    shift 2

    # Validate max_attempts is a positive number
    if ! [[ "$max_attempts" =~ ^[0-9]+$ ]] || [[ "$max_attempts" -le 0 ]]; then
        return 1
    fi

    # Validate delay is a non-negative number
    if ! [[ "$delay" =~ ^[0-9]+$ ]]; then
        return 1
    fi

    local attempt=1
    while [[ $attempt -le $max_attempts ]]; do
        if "$@"; then
            return 0
        fi

        if [[ $attempt -lt $max_attempts ]] && [[ $delay -gt 0 ]]; then
            sleep "$delay"
        fi

        ((attempt++))
    done

    return 1
}

# @description Run a command with a timeout (only the direct child is killed; grandchildren may survive)
# @arg $1 int Timeout in seconds
# @arg $@ string The command and its arguments
# @stdout Command output (if any)
# @stderr Command errors (if any)
# @exitcode 0 Command completed successfully within timeout
# @exitcode 1 Invalid timeout or missing arguments
# @exitcode 124 Command timed out
# @exitcode * Command's exit code if it completed before timeout
# @example
#   shlib::cmd_timeout 5 sleep 2    # succeeds
#   shlib::cmd_timeout 1 sleep 10   # times out with exit code 124
shlib::cmd_timeout() {
    # Requires a timeout and at least one command argument
    if [[ $# -lt 2 ]]; then
        return 1
    fi
    local timeout="$1"
    shift

    # Validate timeout is a positive number
    if ! [[ "$timeout" =~ ^[0-9]+$ ]] || [[ "$timeout" -le 0 ]]; then
        return 1
    fi

    # Run command in background
    "$@" &
    local cmd_pid=$!

    # Start a watchdog timer in background
    # Redirect its fds so the sleep child, if orphaned when the watchdog is
    # killed, cannot hold the caller's stdout pipe open until the timeout
    (
        sleep "$timeout"
        kill -0 "$cmd_pid" 2>/dev/null && kill -TERM "$cmd_pid" 2>/dev/null
    ) </dev/null >/dev/null 2>&1 &
    local watchdog_pid=$!

    # Wait for command to complete; capture the status in condition
    # context so the library's set -e cannot abort before cleanup
    local exit_code=0
    if wait "$cmd_pid" 2>/dev/null; then
        exit_code=0
    else
        exit_code=$?
    fi

    # Kill the watchdog if command finished first
    if kill -0 "$watchdog_pid" 2>/dev/null; then
        kill "$watchdog_pid" 2>/dev/null
    fi
    local watchdog_status=0
    wait "$watchdog_pid" 2>/dev/null || watchdog_status=$?

    # Determine "timed out" from the watchdog's state, not the command's
    # exit code: a command may exit 143/137 on its own. Watchdog status 0
    # means it fired and killed the command; 143 means we killed it after
    # the command finished; 1 means the command was already gone.
    if [[ $watchdog_status -eq 0 ]]; then
        return 124
    fi

    return $exit_code
}

#######################################
# kv
#######################################

# @description Remove all entries from an associative array
# @arg $1 string The name of the associative array variable (without $)
# @exitcode 0 On success
# @example
#   declare -A config
#   config[host]="localhost"
#   config[port]="8080"
#   shlib::kv_clear config
shlib::kv_clear() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    _shlib_ref=()
}

# @description Copy an associative array to another
# @arg $1 string The name of the destination associative array (without $)
# @arg $2 string The name of the source associative array (without $)
# @exitcode 0 On success
# @example
#   declare -A original
#   original[host]="localhost"
#   declare -A copy
#   shlib::kv_copy copy original
shlib::kv_copy() {
    # shellcheck disable=SC2178
    local -n _shlib_dest="$1"
    # shellcheck disable=SC2178
    local -n _shlib_src="$2"
    local _shlib_key

    if [[ "$1" == "$2" ]]; then
        return 0 # Copying a map onto itself is a no-op
    fi

    _shlib_dest=()
    for _shlib_key in "${!_shlib_src[@]}"; do
        _shlib_dest["$_shlib_key"]="${_shlib_src[$_shlib_key]}"
    done
}

# @description Delete a key from an associative array
# @arg $1 string The name of the associative array variable (without $)
# @arg $2 string The key to delete
# @exitcode 0 On success
# @example
#   declare -A config
#   config[host]="localhost"
#   shlib::kv_delete config "host"
shlib::kv_delete() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local _shlib_key="$2"
    unset "_shlib_ref[$_shlib_key]"
}

# @description Check if a key exists in an associative array
# @arg $1 string The name of the associative array variable (without $)
# @arg $2 string The key to check
# @exitcode 0 Key exists
# @exitcode 1 Key does not exist
# @example
#   declare -A config
#   config[host]="localhost"
#   shlib::kv_exists config "host" && echo "exists"
shlib::kv_exists() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local _shlib_key="$2"
    [[ -n "${_shlib_ref[$_shlib_key]+exists}" ]]
}

# @description Find all keys with a specific value
# @arg $1 string The name of the destination array variable (without $)
# @arg $2 string The name of the associative array variable (without $)
# @arg $3 string The value to search for
# @exitcode 0 On success
# @exitcode 1 Destination array aliases the source map
# @example
#   declare -A roles
#   roles[alice]="admin"
#   roles[bob]="user"
#   roles[carol]="admin"
#   shlib::kv_find admins roles "admin"
#   # admins is now: alice carol (order may vary)
shlib::kv_find() {
    # shellcheck disable=SC2178
    local -n _shlib_dest="$1"
    # shellcheck disable=SC2178
    local -n _shlib_src="$2"
    local _shlib_search_value="$3"
    local _shlib_key

    if [[ "$1" == "$2" ]]; then
        return 1
    fi

    _shlib_dest=()
    for _shlib_key in "${!_shlib_src[@]}"; do
        if [[ "${_shlib_src[$_shlib_key]}" == "$_shlib_search_value" ]]; then
            _shlib_dest+=("$_shlib_key")
        fi
    done
}

# @description Get a value by key from an associative array
# @arg $1 string The name of the associative array variable (without $)
# @arg $2 string The key to look up
# @stdout The value associated with the key
# @exitcode 0 Key exists
# @exitcode 1 Key not found
# @example
#   declare -A config
#   config[host]="localhost"
#   shlib::kv_get config "host"  # outputs: localhost
shlib::kv_get() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local _shlib_key="$2"
    if [[ -n "${_shlib_ref[$_shlib_key]+exists}" ]]; then
        printf '%s\n' "${_shlib_ref[$_shlib_key]}"
        return 0
    fi
    return 1
}

# @description Get a value by key with a fallback default
# @arg $1 string The name of the associative array variable (without $)
# @arg $2 string The key to look up
# @arg $3 string The default value if key not found
# @stdout The value associated with the key, or default if not found
# @exitcode 0 On success
# @example
#   declare -A config
#   shlib::kv_getdefault config "port" "8080"  # outputs: 8080
shlib::kv_getdefault() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local _shlib_key="$2"
    local _shlib_default="$3"
    if [[ -n "${_shlib_ref[$_shlib_key]+exists}" ]]; then
        printf '%s\n' "${_shlib_ref[$_shlib_key]}"
    else
        printf '%s\n' "$_shlib_default"
    fi
}

# @description Check if a value exists in an associative array
# @arg $1 string The name of the associative array variable (without $)
# @arg $2 string The value to search for
# @exitcode 0 Value exists
# @exitcode 1 Value does not exist
# @example
#   declare -A config
#   config[host]="localhost"
#   shlib::kv_hasvalue config "localhost" && echo "found"
shlib::kv_hasvalue() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local _shlib_search_value="$2"
    local _shlib_key
    for _shlib_key in "${!_shlib_ref[@]}"; do
        if [[ "${_shlib_ref[$_shlib_key]}" == "$_shlib_search_value" ]]; then
            return 0
        fi
    done
    return 1
}

# @description Get all keys from an associative array into a regular array
# @arg $1 string The name of the destination array variable (without $)
# @arg $2 string The name of the associative array variable (without $)
# @exitcode 0 On success
# @example
#   declare -A config
#   config[host]="localhost"
#   config[port]="8080"
#   shlib::kv_keys keys config
#   # keys is now an array of: host port (order may vary)
shlib::kv_keys() {
    # shellcheck disable=SC2178
    local -n _shlib_dest="$1"
    # shellcheck disable=SC2178
    local -n _shlib_src="$2"
    _shlib_dest=("${!_shlib_src[@]}")
}

# @description Get the count of entries in an associative array
# @arg $1 string The name of the associative array variable (without $)
# @stdout The number of key-value pairs
# @exitcode 0 On success
# @example
#   declare -A config
#   config[host]="localhost"
#   config[port]="8080"
#   shlib::kv_len config  # outputs: 2
shlib::kv_len() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    # -v covers maps with values; the declare -p fallback (which prints
    # no "=" for declared-but-unset names) covers empty and unset maps.
    # The subshell only runs on that rare fallback path.
    if [[ -v $1 || $(declare -p "$1" 2>/dev/null) == *"="* ]]; then
        printf '%s\n' "${#_shlib_ref[@]}"
        return 0
    fi
    printf '0\n'
}

# @description Apply a transformation command to all values
# @arg $1 string The name of the associative array variable (without $)
# @arg $2 string The command to apply (receives value via stdin, outputs to stdout; trailing newlines in the output are stripped)
# @exitcode 0 On success
# @exitcode 1 Transform command failed
# @example
#   declare -A data
#   data[name]="hello"
#   data[greeting]="world"
#   shlib::kv_map data 'tr a-z A-Z'
#   # data is now: name=HELLO greeting=WORLD
shlib::kv_map() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local _shlib_cmd="$2"
    local _shlib_key _shlib_value _shlib_new_value
    for _shlib_key in "${!_shlib_ref[@]}"; do
        _shlib_value="${_shlib_ref[$_shlib_key]}"
        # Command substitution strips trailing newlines from the
        # transform output (documented limitation); a failing transform
        # aborts the map with exit code 1 instead of aborting the caller.
        if ! _shlib_new_value=$(eval "$_shlib_cmd" <<<"$_shlib_value"); then
            return 1
        fi
        _shlib_ref["$_shlib_key"]="$_shlib_new_value"
    done
}

# @description Merge multiple associative arrays (later arrays override earlier)
# @arg $1 string The name of the destination associative array (without $)
# @arg $@ string Names of source associative arrays to merge (without $)
# @exitcode 0 On success
# @example
#   declare -A defaults
#   defaults[host]="localhost"
#   defaults[port]="80"
#   declare -A overrides
#   overrides[port]="8080"
#   declare -A result
#   shlib::kv_merge result defaults overrides
#   # result is now: host=localhost port=8080
shlib::kv_merge() {
    # shellcheck disable=SC2178
    local -n _shlib_dest="$1"
    shift

    # Merge into a temporary map first so dest may safely alias a source
    local -A _shlib_merged=()
    local _shlib_src_name _shlib_key
    for _shlib_src_name in "$@"; do
        local -n _shlib_src="$_shlib_src_name"
        for _shlib_key in "${!_shlib_src[@]}"; do
            _shlib_merged["$_shlib_key"]="${_shlib_src[$_shlib_key]}"
        done
    done
    _shlib_dest=()
    for _shlib_key in "${!_shlib_merged[@]}"; do
        _shlib_dest["$_shlib_key"]="${_shlib_merged[$_shlib_key]}"
    done
}

# @description Print key-value pairs one per line
# @arg $1 string The name of the associative array variable (without $)
# @arg $2 string Key-value separator (default: "=")
# @stdout Each key-value pair on its own line
# @exitcode 0 On success
# @example
#   declare -A config
#   config[host]="localhost"
#   config[port]="8080"
#   shlib::kv_print config
#   # outputs:
#   # host=localhost
#   # port=8080
shlib::kv_print() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local _shlib_kv_sep="${2:-=}"
    local _shlib_key
    for _shlib_key in "${!_shlib_ref[@]}"; do
        printf '%s%s%s\n' "$_shlib_key" "$_shlib_kv_sep" "${_shlib_ref[$_shlib_key]}"
    done
}

# @description Print key-value pairs on one line with separators (no trailing newline)
# @arg $1 string The name of the associative array variable (without $)
# @arg $2 string Key-value separator (default: "=")
# @arg $3 string Pair separator (default: " ")
# @stdout Key-value pairs joined by separators, without trailing newline
# @exitcode 0 On success
# @example
#   declare -A config
#   config[host]="localhost"
#   config[port]="8080"
#   shlib::kv_printn config           # outputs: host=localhost port=8080 (no newline)
#   shlib::kv_printn config ":" ", "  # outputs: host:localhost, port:8080 (no newline)
shlib::kv_printn() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local _shlib_kv_sep="${2:-=}"
    local _shlib_pair_sep="${3:- }"
    local _shlib_key _shlib_first=1
    for _shlib_key in "${!_shlib_ref[@]}"; do
        if [[ $_shlib_first -eq 1 ]]; then
            _shlib_first=0
        else
            printf '%s' "$_shlib_pair_sep"
        fi
        printf '%s%s%s' "$_shlib_key" "$_shlib_kv_sep" "${_shlib_ref[$_shlib_key]}"
    done
}

# @description Set a key-value pair in an associative array
# @arg $1 string The name of the associative array variable (without $)
# @arg $2 string The key to set
# @arg $3 string The value to set
# @exitcode 0 On success
# @example
#   declare -A config
#   shlib::kv_set config "host" "localhost"
shlib::kv_set() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local _shlib_key="$2"
    local _shlib_value="$3"
    _shlib_ref["$_shlib_key"]="$_shlib_value"
}

# @description Get all values from an associative array into a regular array
# @arg $1 string The name of the destination array variable (without $)
# @arg $2 string The name of the associative array variable (without $)
# @exitcode 0 On success
# @example
#   declare -A config
#   config[host]="localhost"
#   config[port]="8080"
#   shlib::kv_values values config
#   # values is now an array of: localhost 8080 (order may vary)
shlib::kv_values() {
    # shellcheck disable=SC2178
    local -n _shlib_dest="$1"
    # shellcheck disable=SC2178
    local -n _shlib_src="$2"
    _shlib_dest=("${_shlib_src[@]}")
}

#######################################
# msg
#######################################

# @description Print a colorized error message to stderr (with newline)
# @arg $@ string The error message to print
# @stderr The message prefixed with ISO8601 timestamp and red "error: " followed by newline
# @exitcode 0 On success
# @example
#   shlib::msg_cerror "Something went wrong"
#   # outputs: [2024-01-01T12:00:00-05:00] error: Something went wrong (with ANSI color codes)
shlib::msg_cerror() {
    local IFS=' '
    local ts
    ts=$(date +%Y-%m-%dT%H:%M:%S%z)
    ts="${ts:0:22}:${ts:22}"
    printf '[%s] \033[31merror:\033[0m %s\n' "$ts" "$*" >&2
}

# @description Print a colorized error message to stderr (without newline)
# @arg $@ string The error message to print
# @stderr The message prefixed with ISO8601 timestamp and red "error: "
# @exitcode 0 On success
# @example
#   shlib::msg_cerrorn "Something went wrong"
#   # outputs: [2024-01-01T12:00:00-05:00] error: Something went wrong (with ANSI color codes)
shlib::msg_cerrorn() {
    local IFS=' '
    local ts
    ts=$(date +%Y-%m-%dT%H:%M:%S%z)
    ts="${ts:0:22}:${ts:22}"
    printf '[%s] \033[31merror:\033[0m %s' "$ts" "$*" >&2
}

# @description Print a colorized info message to stdout (with newline)
# @arg $@ string The info message to print
# @stdout The message prefixed with ISO8601 timestamp and blue "info: " followed by newline
# @exitcode 0 On success
# @example
#   shlib::msg_cinfo "Processing complete"
#   # outputs: [2024-01-01T12:00:00-05:00] info: Processing complete (with ANSI color codes)
shlib::msg_cinfo() {
    local IFS=' '
    local ts
    ts=$(date +%Y-%m-%dT%H:%M:%S%z)
    ts="${ts:0:22}:${ts:22}"
    printf '[%s] \033[34minfo:\033[0m %s\n' "$ts" "$*"
}

# @description Print a colorized info message to stdout (without newline)
# @arg $@ string The info message to print
# @stdout The message prefixed with ISO8601 timestamp and blue "info: "
# @exitcode 0 On success
# @example
#   shlib::msg_cinfon "Processing file"
#   # outputs: [2024-01-01T12:00:00-05:00] info: Processing file (with ANSI color codes)
shlib::msg_cinfon() {
    local IFS=' '
    local ts
    ts=$(date +%Y-%m-%dT%H:%M:%S%z)
    ts="${ts:0:22}:${ts:22}"
    printf '[%s] \033[34minfo:\033[0m %s' "$ts" "$*"
}

# @description Print a colorized warning message to stdout (with newline)
# @arg $@ string The warning message to print
# @stdout The message prefixed with ISO8601 timestamp and yellow "warning: " followed by newline
# @exitcode 0 On success
# @example
#   shlib::msg_cwarn "This might cause issues"
#   # outputs: [2024-01-01T12:00:00-05:00] warning: This might cause issues (with ANSI color codes)
shlib::msg_cwarn() {
    local IFS=' '
    local ts
    ts=$(date +%Y-%m-%dT%H:%M:%S%z)
    ts="${ts:0:22}:${ts:22}"
    printf '[%s] \033[33mwarning:\033[0m %s\n' "$ts" "$*"
}

# @description Print a colorized warning message to stdout (without newline)
# @arg $@ string The warning message to print
# @stdout The message prefixed with ISO8601 timestamp and yellow "warning: "
# @exitcode 0 On success
# @example
#   shlib::msg_cwarnn "This might cause issues"
#   # outputs: [2024-01-01T12:00:00-05:00] warning: This might cause issues (with ANSI color codes)
shlib::msg_cwarnn() {
    local IFS=' '
    local ts
    ts=$(date +%Y-%m-%dT%H:%M:%S%z)
    ts="${ts:0:22}:${ts:22}"
    printf '[%s] \033[33mwarning:\033[0m %s' "$ts" "$*"
}

# @description Print a debug message to stderr (only when SHLIB_DEBUG is set)
# @arg $@ string The debug message to print
# @stderr The message prefixed with ISO8601 timestamp and "debug: " followed by newline
# @exitcode 0 On success (message printed or suppressed)
# @example
#   export SHLIB_DEBUG=1
#   shlib::msg_debug "Processing item $i"
shlib::msg_debug() {
    if [[ -z "${SHLIB_DEBUG:-}" ]]; then
        return 0
    fi

    local IFS=' '
    local ts
    ts=$(date +%Y-%m-%dT%H:%M:%S%z)
    ts="${ts:0:22}:${ts:22}"
    printf '[%s] debug: %s\n' "$ts" "$*" >&2
}

# @description Print an emoji error message to stderr (with newline)
# @arg $@ string The error message to print
# @stderr The message prefixed with ISO8601 timestamp and "❌️  " followed by newline
# @exitcode 0 On success
# @example
#   shlib::msg_eerror "Something went wrong"
#   # outputs: [2024-01-01T12:00:00-05:00] ❌️  Something went wrong
shlib::msg_eerror() {
    local IFS=' '
    local ts
    ts=$(date +%Y-%m-%dT%H:%M:%S%z)
    ts="${ts:0:22}:${ts:22}"
    printf '[%s] ❌️  %s\n' "$ts" "$*" >&2
}

# @description Print an emoji error message to stderr (without newline)
# @arg $@ string The error message to print
# @stderr The message prefixed with ISO8601 timestamp and "❌️  "
# @exitcode 0 On success
# @example
#   shlib::msg_eerrorn "Something went wrong"
#   # outputs: [2024-01-01T12:00:00-05:00] ❌️  Something went wrong
shlib::msg_eerrorn() {
    local IFS=' '
    local ts
    ts=$(date +%Y-%m-%dT%H:%M:%S%z)
    ts="${ts:0:22}:${ts:22}"
    printf '[%s] ❌️  %s' "$ts" "$*" >&2
}

# @description Print an emoji info message to stdout (with newline)
# @arg $@ string The info message to print
# @stdout The message prefixed with ISO8601 timestamp and "ℹ️  " followed by newline
# @exitcode 0 On success
# @example
#   shlib::msg_einfo "Processing complete"
#   # outputs: [2024-01-01T12:00:00-05:00] ℹ️  Processing complete
shlib::msg_einfo() {
    local IFS=' '
    local ts
    ts=$(date +%Y-%m-%dT%H:%M:%S%z)
    ts="${ts:0:22}:${ts:22}"
    printf '[%s] ℹ️  %s\n' "$ts" "$*"
}

# @description Print an emoji info message to stdout (without newline)
# @arg $@ string The info message to print
# @stdout The message prefixed with ISO8601 timestamp and "ℹ️  "
# @exitcode 0 On success
# @example
#   shlib::msg_einfon "Processing file"
#   # outputs: [2024-01-01T12:00:00-05:00] ℹ️  Processing file
shlib::msg_einfon() {
    local IFS=' '
    local ts
    ts=$(date +%Y-%m-%dT%H:%M:%S%z)
    ts="${ts:0:22}:${ts:22}"
    printf '[%s] ℹ️  %s' "$ts" "$*"
}

# @description Print an error message to stderr (with newline)
# @arg $@ string The error message to print
# @stderr The message prefixed with ISO8601 timestamp and "error: " followed by newline
# @exitcode 0 On success
# @example
#   shlib::msg_error "Something went wrong"
#   # outputs: [2024-01-01T12:00:00-05:00] error: Something went wrong
shlib::msg_error() {
    local IFS=' '
    local ts
    ts=$(date +%Y-%m-%dT%H:%M:%S%z)
    ts="${ts:0:22}:${ts:22}"
    printf '[%s] error: %s\n' "$ts" "$*" >&2
}

# @description Print an error message to stderr (without newline)
# @arg $@ string The error message to print
# @stderr The message prefixed with ISO8601 timestamp and "error: "
# @exitcode 0 On success
# @example
#   shlib::msg_errorn "Something went wrong"
#   # outputs: [2024-01-01T12:00:00-05:00] error: Something went wrong
shlib::msg_errorn() {
    local IFS=' '
    local ts
    ts=$(date +%Y-%m-%dT%H:%M:%S%z)
    ts="${ts:0:22}:${ts:22}"
    printf '[%s] error: %s' "$ts" "$*" >&2
}

# @description Print an emoji warning message to stdout (with newline)
# @arg $@ string The warning message to print
# @stdout The message prefixed with ISO8601 timestamp and "⚠️  " followed by newline
# @exitcode 0 On success
# @example
#   shlib::msg_ewarn "This might cause issues"
#   # outputs: [2024-01-01T12:00:00-05:00] ⚠️  This might cause issues
shlib::msg_ewarn() {
    local IFS=' '
    local ts
    ts=$(date +%Y-%m-%dT%H:%M:%S%z)
    ts="${ts:0:22}:${ts:22}"
    printf '[%s] ⚠️  %s\n' "$ts" "$*"
}

# @description Print an emoji warning message to stdout (without newline)
# @arg $@ string The warning message to print
# @stdout The message prefixed with ISO8601 timestamp and "⚠️  "
# @exitcode 0 On success
# @example
#   shlib::msg_ewarnn "This might cause issues"
#   # outputs: [2024-01-01T12:00:00-05:00] ⚠️  This might cause issues
shlib::msg_ewarnn() {
    local IFS=' '
    local ts
    ts=$(date +%Y-%m-%dT%H:%M:%S%z)
    ts="${ts:0:22}:${ts:22}"
    printf '[%s] ⚠️  %s' "$ts" "$*"
}

# @description Print an info message to stdout (with newline)
# @arg $@ string The info message to print
# @stdout The message prefixed with ISO8601 timestamp and "info: " followed by newline
# @exitcode 0 On success
# @example
#   shlib::msg_info "Processing complete"
#   # outputs: [2024-01-01T12:00:00-05:00] info: Processing complete
shlib::msg_info() {
    local IFS=' '
    local ts
    ts=$(date +%Y-%m-%dT%H:%M:%S%z)
    ts="${ts:0:22}:${ts:22}"
    printf '[%s] info: %s\n' "$ts" "$*"
}

# @description Print an info message to stdout (without newline)
# @arg $@ string The info message to print
# @stdout The message prefixed with ISO8601 timestamp and "info: "
# @exitcode 0 On success
# @example
#   shlib::msg_infon "Processing file"
#   # outputs: [2024-01-01T12:00:00-05:00] info: Processing file
shlib::msg_infon() {
    local IFS=' '
    local ts
    ts=$(date +%Y-%m-%dT%H:%M:%S%z)
    ts="${ts:0:22}:${ts:22}"
    printf '[%s] info: %s' "$ts" "$*"
}

# @description Print a failure status indicator (with newline)
# @arg $@ string The message to print
# @stdout Red X followed by message and newline
# @exitcode 0 On success
# @example
#   shlib::msg_statusfail "Task failed"
shlib::msg_statusfail() {
    local IFS=' '
    printf '\033[31m✖\033[0m  %s\n' "$*"
}

# @description Print a failure status indicator (without newline)
# @arg $@ string The message to print
# @stdout Red X followed by message
# @exitcode 0 On success
# @example
#   shlib::msg_statusfailn "Task failed"
shlib::msg_statusfailn() {
    local IFS=' '
    printf '\033[31m✖\033[0m  %s' "$*"
}

# @description Print a success status indicator (with newline)
# @arg $@ string The message to print
# @stdout Green checkmark followed by message and newline
# @exitcode 0 On success
# @example
#   shlib::msg_statusok "Task completed"
shlib::msg_statusok() {
    local IFS=' '
    printf '\033[32m✔\033[0m  %s\n' "$*"
}

# @description Print a success status indicator (without newline)
# @arg $@ string The message to print
# @stdout Green checkmark followed by message
# @exitcode 0 On success
# @example
#   shlib::msg_statusokn "Task completed"
shlib::msg_statusokn() {
    local IFS=' '
    printf '\033[32m✔\033[0m  %s' "$*"
}

# @description Print a pending status indicator (with newline)
# @arg $@ string The message to print
# @stdout Yellow hourglass followed by message and newline
# @exitcode 0 On success
# @example
#   shlib::msg_statuspending "Waiting..."
shlib::msg_statuspending() {
    local IFS=' '
    printf '\033[33m⏳\033[0m  %s\n' "$*"
}

# @description Print a pending status indicator (without newline)
# @arg $@ string The message to print
# @stdout Yellow hourglass followed by message
# @exitcode 0 On success
# @example
#   shlib::msg_statuspendingn "Waiting..."
shlib::msg_statuspendingn() {
    local IFS=' '
    printf '\033[33m⏳\033[0m  %s' "$*"
}

# @description Print a warning message to stdout (with newline)
# @arg $@ string The warning message to print
# @stdout The message prefixed with ISO8601 timestamp and "warning: " followed by newline
# @exitcode 0 On success
# @example
#   shlib::msg_warn "This might cause issues"
#   # outputs: [2024-01-01T12:00:00-05:00] warning: This might cause issues
shlib::msg_warn() {
    local IFS=' '
    local ts
    ts=$(date +%Y-%m-%dT%H:%M:%S%z)
    ts="${ts:0:22}:${ts:22}"
    printf '[%s] warning: %s\n' "$ts" "$*"
}

# @description Print a warning message to stdout (without newline)
# @arg $@ string The warning message to print
# @stdout The message prefixed with ISO8601 timestamp and "warning: "
# @exitcode 0 On success
# @example
#   shlib::msg_warnn "This might cause issues"
#   # outputs: [2024-01-01T12:00:00-05:00] warning: This might cause issues
shlib::msg_warnn() {
    local IFS=' '
    local ts
    ts=$(date +%Y-%m-%dT%H:%M:%S%z)
    ts="${ts:0:22}:${ts:22}"
    printf '[%s] warning: %s' "$ts" "$*"
}

#######################################
# path
#######################################

# @description Convert a path to an absolute path starting from /
# @arg $1 string The path to make absolute
# @stdout The absolute path (relative paths are prefixed with $PWD)
# @exitcode 0 On success
# @example
#   shlib::path_absolute "foo/bar"
#   # outputs: /current/working/dir/foo/bar
#   shlib::path_absolute "/already/absolute"
#   # outputs: /already/absolute
#   shlib::path_absolute "../up"
#   # outputs: /parent/dir/up
shlib::path_absolute() {
    local _shlib_path="$1"

    if [[ "$_shlib_path" == /* ]]; then
        # Already absolute, just normalize
        shlib::path_normalize "$_shlib_path"
    else
        # Relative path: prepend PWD and normalize
        shlib::path_normalize "$PWD/$_shlib_path"
    fi
}

# @description Expand leading tilde (~) to the home directory
# @arg $1 string The path to expand
# @stdout The path with ~ expanded to $HOME
# @exitcode 0 On success
# @example
#   shlib::path_expand_tilde "~/documents"
#   # outputs: /home/user/documents
#   shlib::path_expand_tilde "~"
#   # outputs: /home/user
shlib::path_expand_tilde() {
    local _shlib_path="$1"

    if [[ "$_shlib_path" == "~" ]]; then
        printf '%s' "$HOME"
    elif [[ "$_shlib_path" == "~"/* ]]; then
        printf '%s%s' "$HOME" "${_shlib_path:1}"
    else
        printf '%s' "$_shlib_path"
    fi
}

# @description Check if a path is a directory
# @arg $1 string The path to check
# @exitcode 0 Path is a directory
# @exitcode 1 Path is not a directory
# @example
#   shlib::path_is_dir "/home" && echo "is a directory"
shlib::path_is_dir() {
    [[ -d "$1" ]]
}

# @description Check if a file is empty or a directory has no entries
# @arg $1 string The path to check
# @exitcode 0 File is zero bytes, directory has no entries
# @exitcode 1 File has content or directory contains entries
# @exitcode 2 Path does not exist
# @example
#   shlib::path_is_empty "/tmp/empty_file" && echo "empty"
#   shlib::path_is_empty "/tmp/empty_dir" && echo "empty"
#   shlib::path_is_empty "/nonexistent" || echo "error: path does not exist"
shlib::path_is_empty() {
    local _shlib_path="$1"

    if [[ ! -e "$_shlib_path" ]]; then
        return 2
    fi

    if [[ -d "$_shlib_path" ]]; then
        # Directory: check if it contains any entries (excluding . and ..)
        local _shlib_entry
        for _shlib_entry in "$_shlib_path"/* "$_shlib_path"/.[^.]* "$_shlib_path"/..?*; do
            [[ -e "$_shlib_entry" ]] && return 1
        done
        return 0
    else
        # File: check if zero size
        [[ ! -s "$_shlib_path" ]]
    fi
}

# @description Check if a path is a regular file
# @arg $1 string The path to check
# @exitcode 0 Path is a regular file
# @exitcode 1 Path is not a regular file
# @example
#   shlib::path_is_file "/etc/passwd" && echo "is a file"
shlib::path_is_file() {
    [[ -f "$1" ]]
}

# @description Check if a path is readable
# @arg $1 string The path to check
# @exitcode 0 Path is readable
# @exitcode 1 Path is not readable
# @example
#   shlib::path_is_readable "/etc/passwd" && echo "readable"
shlib::path_is_readable() {
    [[ -r "$1" ]]
}

# @description Check if a path is writable
# @arg $1 string The path to check
# @exitcode 0 Path is writable
# @exitcode 1 Path is not writable
# @example
#   shlib::path_is_writable "/tmp" && echo "writable"
shlib::path_is_writable() {
    [[ -w "$1" ]]
}

# @description Join path components with a slash
# @arg $@ string Path components to join
# @stdout The joined path
# @exitcode 0 On success
# @example
#   shlib::path_join "/usr" "local" "bin"
#   # outputs: /usr/local/bin
#   shlib::path_join "a" "b" "c"
#   # outputs: a/b/c
shlib::path_join() {
    local _shlib_result=""
    local _shlib_component

    for _shlib_component in "$@"; do
        if [[ -z "$_shlib_result" ]]; then
            _shlib_result="$_shlib_component"
        elif [[ "$_shlib_result" == */ ]]; then
            _shlib_result="${_shlib_result}${_shlib_component#/}"
        else
            _shlib_result="${_shlib_result}/${_shlib_component#/}"
        fi
    done

    printf '%s' "$_shlib_result"
}

# @description Normalize a path textually (resolve ., .., duplicate slashes)
# @arg $1 string The path to normalize
# @stdout The normalized path
# @exitcode 0 On success
# @example
#   shlib::path_normalize "/a/./b/../c"
#   # outputs: /a/c
#   shlib::path_normalize "a//b/./c"
#   # outputs: a/b/c
shlib::path_normalize() {
    local _shlib_path="$1"
    local _shlib_is_absolute=0
    local -a _shlib_parts=()
    local -a _shlib_normalized=()
    local _shlib_part
    local _shlib_result=""

    # Check if absolute
    if [[ "$_shlib_path" == /* ]]; then
        _shlib_is_absolute=1
    fi

    # Split on slashes
    IFS='/' read -ra _shlib_parts <<<"$_shlib_path"

    # Process each part
    for _shlib_part in "${_shlib_parts[@]}"; do
        case "$_shlib_part" in
            "" | ".")
                # Empty (from //) or current dir - skip
                ;;
            "..")
                # Parent dir - pop last if it's a normal dir (not another ..)
                if [[ ${#_shlib_normalized[@]} -gt 0 ]]; then
                    local _shlib_last=$((${#_shlib_normalized[@]} - 1))
                    if [[ "${_shlib_normalized[_shlib_last]}" != ".." ]]; then
                        unset '_shlib_normalized[_shlib_last]'
                    elif [[ $_shlib_is_absolute -eq 0 ]]; then
                        # Relative path: consecutive .. are kept
                        _shlib_normalized+=("..")
                    fi
                elif [[ $_shlib_is_absolute -eq 0 ]]; then
                    # Relative path: keep leading ..
                    _shlib_normalized+=("..")
                fi
                ;;
            *)
                _shlib_normalized+=("$_shlib_part")
                ;;
        esac
    done

    # Build result
    if [[ $_shlib_is_absolute -eq 1 ]]; then
        _shlib_result="/"
    fi

    local _shlib_first=1
    for _shlib_part in "${_shlib_normalized[@]}"; do
        if [[ $_shlib_first -eq 1 && $_shlib_is_absolute -eq 1 ]]; then
            _shlib_result="${_shlib_result}${_shlib_part}"
            _shlib_first=0
        elif [[ $_shlib_first -eq 1 ]]; then
            _shlib_result="$_shlib_part"
            _shlib_first=0
        else
            _shlib_result="${_shlib_result}/${_shlib_part}"
        fi
    done

    # Handle root case
    if [[ -z "$_shlib_result" && $_shlib_is_absolute -eq 1 ]]; then
        _shlib_result="/"
    fi

    printf '%s' "$_shlib_result"
}

# @description Shrink home directory prefix to tilde (~)
# @arg $1 string The path to shrink
# @stdout The path with $HOME replaced by ~
# @exitcode 0 On success
# @example
#   shlib::path_shrink_tilde "/home/user/documents"
#   # outputs: ~/documents
#   shlib::path_shrink_tilde "/home/user"
#   # outputs: ~
shlib::path_shrink_tilde() {
    local _shlib_path="$1"

    if [[ -z "$HOME" ]]; then
        printf '%s' "$_shlib_path"
        return 0
    fi

    if [[ "$_shlib_path" == "$HOME" ]]; then
        printf '~'
    elif [[ "$_shlib_path" == "$HOME"/* ]]; then
        printf '~%s' "${_shlib_path#"$HOME"}"
    else
        printf '%s' "$_shlib_path"
    fi
}

#######################################
# strings
#######################################

# @description Check if a string contains a substring
# @arg $1 string The string to search in
# @arg $2 string The substring to search for
# @exitcode 0 String contains substring
# @exitcode 1 String does not contain substring
# @example
#   shlib::str_contains "hello world" "world" && echo "found"
shlib::str_contains() {
    [[ "$1" == *"$2"* ]]
}

# @description Check if a string ends with a suffix
# @arg $1 string The string to check
# @arg $2 string The suffix to check for
# @exitcode 0 String ends with suffix
# @exitcode 1 String does not end with suffix
# @example
#   shlib::str_endswith "hello world" "world" && echo "yes"
shlib::str_endswith() {
    [[ "$1" == *"$2" ]]
}

# @description Check if a string is a valid float number
# @arg $1 string The string to check
# @exitcode 0 String is a valid float
# @exitcode 1 String is not a valid float
# @example
#   shlib::str_is_float "3.14" && echo "valid"
#   shlib::str_is_float "42" && echo "also valid (integer)"
shlib::str_is_float() {
    [[ "$1" =~ ^-?[0-9]*\.?[0-9]+$ ]] || [[ "$1" =~ ^-?[0-9]+$ ]]
}

# @description Check if a string is a valid integer
# @arg $1 string The string to check
# @exitcode 0 String is a valid integer
# @exitcode 1 String is not a valid integer
# @example
#   shlib::str_is_integer "42" && echo "valid"
#   shlib::str_is_integer "3.14" || echo "not an integer"
shlib::str_is_integer() {
    [[ "$1" =~ ^-?[0-9]+$ ]]
}

# @description Check if a string is empty or contains only whitespace
# @arg $1 string The string to check
# @exitcode 0 String is empty or whitespace only
# @exitcode 1 String contains non-whitespace characters
# @example
#   shlib::str_isempty "   " && echo "empty"
shlib::str_isempty() {
    local _shlib_trimmed
    _shlib_trimmed="${1#"${1%%[![:space:]]*}"}"
    _shlib_trimmed="${_shlib_trimmed%"${_shlib_trimmed##*[![:space:]]}"}"
    [[ -z "$_shlib_trimmed" ]]
}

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

# @description Get the length of a string
# @arg $1 string The string to measure
# @stdout The length of the string
# @exitcode 0 On success
# @example
#   shlib::str_len "hello"
shlib::str_len() {
    printf '%s\n' "${#1}"
}

# @description Remove leading whitespace from a string
# @arg $1 string The string to trim
# @stdout The string with leading whitespace removed
# @exitcode 0 On success
# @example
#   shlib::str_ltrim "  hello world"
shlib::str_ltrim() {
    local _shlib_str="$1"
    printf '%s\n' "${_shlib_str#"${_shlib_str%%[![:space:]]*}"}"
}

# @description Pad a string on the left to a specified length
# @arg $1 string The string to pad
# @arg $2 int The desired total length
# @arg $3 string The padding string (default: space), truncated to fit
# @stdout The padded string
# @exitcode 0 On success
# @exitcode 1 Invalid length (non-integer or negative)
# @example
#   shlib::str_padleft "42" 5 "0"  # outputs "00042"
shlib::str_padleft() {
    local _shlib_str="$1"
    local _shlib_len="$2"
    local _shlib_pad="${3:- }"
    if ! [[ "$_shlib_len" =~ ^[0-9]+$ ]]; then
        return 1
    fi
    _shlib_len=$((10#$_shlib_len))
    local _shlib_needed=$((_shlib_len - ${#_shlib_str}))
    if ((_shlib_needed <= 0)); then
        printf '%s\n' "$_shlib_str"
        return 0
    fi
    # Build the padding by doubling, then truncate to the exact width
    # so multi-character pads never overshoot the desired length
    local _shlib_padding="$_shlib_pad"
    while ((${#_shlib_padding} < _shlib_needed)); do
        _shlib_padding="${_shlib_padding}${_shlib_padding}"
    done
    _shlib_padding="${_shlib_padding:0:_shlib_needed}"
    printf '%s%s\n' "$_shlib_padding" "$_shlib_str"
}

# @description Pad a string on the right to a specified length
# @arg $1 string The string to pad
# @arg $2 int The desired total length
# @arg $3 string The padding string (default: space), truncated to fit
# @stdout The padded string
# @exitcode 0 On success
# @exitcode 1 Invalid length (non-integer or negative)
# @example
#   shlib::str_padright "hi" 5 "-"  # outputs "hi---"
shlib::str_padright() {
    local _shlib_str="$1"
    local _shlib_len="$2"
    local _shlib_pad="${3:- }"
    if ! [[ "$_shlib_len" =~ ^[0-9]+$ ]]; then
        return 1
    fi
    _shlib_len=$((10#$_shlib_len))
    local _shlib_needed=$((_shlib_len - ${#_shlib_str}))
    if ((_shlib_needed <= 0)); then
        printf '%s\n' "$_shlib_str"
        return 0
    fi
    # Build the padding by doubling, then truncate to the exact width
    # so multi-character pads never overshoot the desired length
    local _shlib_padding="$_shlib_pad"
    while ((${#_shlib_padding} < _shlib_needed)); do
        _shlib_padding="${_shlib_padding}${_shlib_padding}"
    done
    _shlib_padding="${_shlib_padding:0:_shlib_needed}"
    printf '%s%s\n' "$_shlib_str" "$_shlib_padding"
}

# @description Repeat a string N times
# @arg $1 string The string to repeat
# @arg $2 int The number of times to repeat (default: 1)
# @stdout The repeated string
# @exitcode 0 On success
# @exitcode 1 Invalid count (non-integer)
# @example
#   shlib::str_repeat "ab" 3  # outputs "ababab"
#   shlib::str_repeat "-" 10  # outputs "----------"
shlib::str_repeat() {
    local _shlib_str="$1"
    local _shlib_count="${2:-1}"
    if ! [[ "$_shlib_count" =~ ^-?[0-9]+$ ]]; then
        return 1
    fi
    # Normalize the sign and leading zeros so arithmetic never treats
    # them as octal
    local _shlib_neg=0
    [[ "$_shlib_count" == -* ]] && _shlib_neg=1
    _shlib_count="${_shlib_count#-}"
    _shlib_count=$((10#$_shlib_count))
    [[ $_shlib_neg -eq 1 ]] && _shlib_count=$((-_shlib_count))

    # Build the result by doubling: O(log n) string copies instead of
    # one concatenation per repetition
    local _shlib_result="" _shlib_block="$_shlib_str"
    while ((_shlib_count > 0)); do
        if ((_shlib_count & 1)); then
            _shlib_result="${_shlib_result}${_shlib_block}"
        fi
        _shlib_block="${_shlib_block}${_shlib_block}"
        _shlib_count=$((_shlib_count >> 1))
    done
    printf '%s\n' "$_shlib_result"
}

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

# @description Remove trailing whitespace from a string
# @arg $1 string The string to trim
# @stdout The string with trailing whitespace removed
# @exitcode 0 On success
# @example
#   shlib::str_rtrim "hello world  "
shlib::str_rtrim() {
    local _shlib_str="$1"
    printf '%s\n' "${_shlib_str%"${_shlib_str##*[![:space:]]}"}"
}

# @description Split a string into an array using a separator
# @arg $1 string The name of the array variable to store results (without $)
# @arg $2 string The string to split
# @arg $3 string The separator (default: " ")
# @exitcode 0 On success
# @example
#   shlib::str_split result "a,b,c" ","
#   # result is now (a b c)
shlib::str_split() {
    # shellcheck disable=SC2178
    local -n _shlib_ref="$1"
    local _shlib_str="$2"
    local _shlib_sep="${3- }"

    # Initialize array as empty
    _shlib_ref=()

    # Handle empty string
    [[ -z "$_shlib_str" ]] && return 0

    # Handle empty separator - split into characters
    if [[ -z "$_shlib_sep" ]]; then
        local _shlib_i
        for ((_shlib_i = 0; _shlib_i < ${#_shlib_str}; _shlib_i++)); do
            _shlib_ref+=("${_shlib_str:_shlib_i:1}")
        done
        return 0
    fi

    # Split string by separator
    local _shlib_remaining="$_shlib_str"
    local _shlib_part

    while true; do
        if [[ "$_shlib_remaining" == *"$_shlib_sep"* ]]; then
            _shlib_part="${_shlib_remaining%%"$_shlib_sep"*}"
            _shlib_ref+=("$_shlib_part")
            _shlib_remaining="${_shlib_remaining#*"$_shlib_sep"}"
        else
            # Last part (or only part if no separator found)
            _shlib_ref+=("$_shlib_remaining")
            break
        fi
    done

    return 0
}

# @description Check if a string starts with a prefix
# @arg $1 string The string to check
# @arg $2 string The prefix to check for
# @exitcode 0 String starts with prefix
# @exitcode 1 String does not start with prefix
# @example
#   shlib::str_startswith "hello world" "hello" && echo "yes"
shlib::str_startswith() {
    [[ "$1" == "$2"* ]]
}

# @description Convert a string to lowercase
# @arg $1 string The string to convert
# @stdout The lowercase string
# @exitcode 0 On success
# @example
#   shlib::str_tolower "HELLO"
shlib::str_tolower() {
    local _shlib_str="$1"
    printf '%s\n' "${_shlib_str,,}"
}

# @description Convert a string to uppercase
# @arg $1 string The string to convert
# @stdout The uppercase string
# @exitcode 0 On success
# @example
#   shlib::str_toupper "hello"
shlib::str_toupper() {
    local _shlib_str="$1"
    printf '%s\n' "${_shlib_str^^}"
}

# @description Remove leading and trailing whitespace from a string
# @arg $1 string The string to trim
# @stdout The trimmed string
# @exitcode 0 On success
# @example
#   shlib::str_trim "  hello world  "
shlib::str_trim() {
    local _shlib_str="$1"
    _shlib_str="${_shlib_str#"${_shlib_str%%[![:space:]]*}"}"
    _shlib_str="${_shlib_str%"${_shlib_str##*[![:space:]]}"}"
    printf '%s\n' "$_shlib_str"
}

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

#######################################
# time
#######################################

# @description Add time units to timestamp
# @arg $1 int Unix timestamp
# @arg $2 int Amount to add (can be negative)
# @arg $3 string Unit: seconds, minutes, hours, days, weeks
# @stdout New Unix timestamp
# @exitcode 0 Success
# @exitcode 1 Unknown unit, missing arguments, or non-integer input
# @example
#   shlib::time_add 1704067200 1 days    # add 1 day
#   shlib::time_add 1704067200 -2 hours  # subtract 2 hours
shlib::time_add() {
    if [[ $# -ne 3 ]]; then
        return 1
    fi
    local _shlib_timestamp="$1"
    local _shlib_amount="$2"
    local _shlib_unit="$3"
    local _shlib_multiplier

    # Canonical integers only: no leading zeros (avoids octal interpretation)
    if ! [[ "$_shlib_timestamp" =~ ^-?(0|[1-9][0-9]*)$ && "$_shlib_amount" =~ ^-?(0|[1-9][0-9]*)$ ]]; then
        printf 'shlib::time_add: timestamp and amount must be integers\n' >&2
        return 1
    fi

    case "$_shlib_unit" in
        second | seconds) _shlib_multiplier=1 ;;
        minute | minutes) _shlib_multiplier=60 ;;
        hour | hours) _shlib_multiplier=3600 ;;
        day | days) _shlib_multiplier=86400 ;;
        week | weeks) _shlib_multiplier=604800 ;;
        *)
            printf "shlib::time_add: unknown unit '%s'\n" "$_shlib_unit" >&2
            return 1
            ;;
    esac

    printf '%s\n' "$((_shlib_timestamp + _shlib_amount * _shlib_multiplier))"
}

# @description Calculate difference between timestamps
# @arg $1 int First Unix timestamp
# @arg $2 int Second Unix timestamp
# @arg $3 string Optional unit: seconds (default), minutes, hours, days, weeks
# @stdout Difference (ts1 - ts2) in specified unit (integer division)
# @exitcode 0 Success
# @exitcode 1 Unknown unit, missing arguments, or non-integer input
# @example
#   shlib::time_diff 1704153600 1704067200          # outputs: 86400 (seconds)
#   shlib::time_diff 1704153600 1704067200 hours    # outputs: 24
#   shlib::time_diff 1704153600 1704067200 days     # outputs: 1
shlib::time_diff() {
    if [[ $# -lt 2 ]]; then
        return 1
    fi
    local _shlib_ts1="$1"
    local _shlib_ts2="$2"
    local _shlib_unit="${3:-seconds}"
    local _shlib_divisor

    # Canonical integers only: no leading zeros (avoids octal interpretation)
    if ! [[ "$_shlib_ts1" =~ ^-?(0|[1-9][0-9]*)$ && "$_shlib_ts2" =~ ^-?(0|[1-9][0-9]*)$ ]]; then
        printf 'shlib::time_diff: timestamps must be integers\n' >&2
        return 1
    fi

    case "$_shlib_unit" in
        second | seconds) _shlib_divisor=1 ;;
        minute | minutes) _shlib_divisor=60 ;;
        hour | hours) _shlib_divisor=3600 ;;
        day | days) _shlib_divisor=86400 ;;
        week | weeks) _shlib_divisor=604800 ;;
        *)
            printf "shlib::time_diff: unknown unit '%s'\n" "$_shlib_unit" >&2
            return 1
            ;;
    esac

    printf '%s\n' "$(((_shlib_ts1 - _shlib_ts2) / _shlib_divisor))"
}

# @description Format seconds as human-readable duration
# @arg $1 int Number of seconds
# @arg $2 string Optional format: short (default), long, compact
# @stdout Human-readable duration string
# @exitcode 0 On success
# @example
#   shlib::time_duration 90061              # outputs: 1d 1h 1m 1s
#   shlib::time_duration 90061 long         # outputs: 1 day, 1 hour, 1 minute, 1 second
#   shlib::time_duration 90061 compact      # outputs: 1d1h1m1s
shlib::time_duration() {
    local _shlib_seconds="$1"
    local _shlib_format="${2:-short}"
    local _shlib_negative=""

    # Handle negative durations
    if [[ $_shlib_seconds -lt 0 ]]; then
        _shlib_negative="-"
        _shlib_seconds=$((-_shlib_seconds))
    fi

    local _shlib_days=$((_shlib_seconds / 86400))
    local _shlib_hours=$(((_shlib_seconds % 86400) / 3600))
    local _shlib_mins=$(((_shlib_seconds % 3600) / 60))
    local _shlib_secs=$((_shlib_seconds % 60))

    local _shlib_output=""

    case "$_shlib_format" in
        long)
            # Pure-bash plural suffix: no command substitution, so the
            # assignments cannot fail under the library's set -e
            local -a _shlib_parts=()
            local _shlib_suffix
            _shlib_suffix=s
            [[ $_shlib_days -eq 1 ]] && _shlib_suffix=
            [[ $_shlib_days -gt 0 ]] && _shlib_parts+=("$_shlib_days day$_shlib_suffix")
            _shlib_suffix=s
            [[ $_shlib_hours -eq 1 ]] && _shlib_suffix=
            [[ $_shlib_hours -gt 0 ]] && _shlib_parts+=("$_shlib_hours hour$_shlib_suffix")
            _shlib_suffix=s
            [[ $_shlib_mins -eq 1 ]] && _shlib_suffix=
            [[ $_shlib_mins -gt 0 ]] && _shlib_parts+=("$_shlib_mins minute$_shlib_suffix")
            _shlib_suffix=s
            [[ $_shlib_secs -eq 1 ]] && _shlib_suffix=
            [[ $_shlib_secs -gt 0 || ${#_shlib_parts[@]} -eq 0 ]] && _shlib_parts+=("$_shlib_secs second$_shlib_suffix")

            local _shlib_i
            for ((_shlib_i = 0; _shlib_i < ${#_shlib_parts[@]}; _shlib_i++)); do
                [[ $_shlib_i -gt 0 ]] && _shlib_output="${_shlib_output}, "
                _shlib_output="${_shlib_output}${_shlib_parts[_shlib_i]}"
            done
            ;;
        compact)
            [[ $_shlib_days -gt 0 ]] && _shlib_output="${_shlib_output}${_shlib_days}d"
            [[ $_shlib_hours -gt 0 ]] && _shlib_output="${_shlib_output}${_shlib_hours}h"
            [[ $_shlib_mins -gt 0 ]] && _shlib_output="${_shlib_output}${_shlib_mins}m"
            [[ $_shlib_secs -gt 0 || -z "$_shlib_output" ]] && _shlib_output="${_shlib_output}${_shlib_secs}s"
            ;;
        short | *)
            [[ $_shlib_days -gt 0 ]] && _shlib_output="${_shlib_output}${_shlib_days}d "
            [[ $_shlib_hours -gt 0 ]] && _shlib_output="${_shlib_output}${_shlib_hours}h "
            [[ $_shlib_mins -gt 0 ]] && _shlib_output="${_shlib_output}${_shlib_mins}m "
            [[ $_shlib_secs -gt 0 || -z "$_shlib_output" ]] && _shlib_output="${_shlib_output}${_shlib_secs}s"
            _shlib_output="${_shlib_output% }" # trim trailing space
            ;;
    esac

    printf '%s\n' "$_shlib_negative$_shlib_output"
}

# @description Format elapsed time since start timestamp
# @arg $1 int Start Unix timestamp
# @arg $2 string Optional format: short (default), long, compact
# @stdout Elapsed time as human-readable duration
# @exitcode 0 On success
# @example
#   start=$(shlib::time_now)
#   sleep 5
#   shlib::time_elapsed "$start"  # outputs: 5s
shlib::time_elapsed() {
    local start="$1"
    local format="${2:-short}"
    local now
    now=$(date +%s)
    local elapsed=$((now - start))
    # Copy-paste note: requires shlib::time_duration; include both functions
    # when copying this one standalone (see README copy dependencies).
    shlib::time_duration "$elapsed" "$format"
}

# @description Format Unix timestamp with format string
# @arg $1 int Unix timestamp
# @arg $2 string Format string (strftime compatible)
# @stdout Formatted date/time string (in local time)
# @exitcode 0 Success
# @exitcode 1 Invalid timestamp or format
# @example
#   TZ=UTC shlib::time_fromunix 1704067200 "%Y-%m-%d"  # outputs: 2024-01-01
#   TZ=UTC shlib::time_fromunix 1704067200 "%H:%M:%S"  # outputs: 00:00:00
shlib::time_fromunix() {
    local _shlib_timestamp="$1"
    local _shlib_format="$2"

    # Probe the date dialect once. Trying BSD's -r first is unsafe on GNU:
    # there it treats the timestamp as a file path and prints that file's
    # mtime on success. GNU uses -d @ts; BSD uses -r ts.
    if date -d @0 >/dev/null 2>&1; then
        date -d "@$_shlib_timestamp" +"$_shlib_format"
    else
        date -r "$_shlib_timestamp" +"$_shlib_format"
    fi
}

# @description Check if timestamp A is after timestamp B
# @arg $1 int First Unix timestamp
# @arg $2 int Second Unix timestamp
# @exitcode 0 ts1 > ts2
# @exitcode 1 ts1 <= ts2
# @exitcode 2 Invalid input (missing or non-integer arguments)
# @example
#   shlib::time_isafter 1704153600 1704067200 && echo "later"
shlib::time_isafter() {
    if [[ $# -ne 2 ]] || ! [[ "$1" =~ ^-?(0|[1-9][0-9]*)$ && "$2" =~ ^-?(0|[1-9][0-9]*)$ ]]; then
        return 2
    fi
    [[ "$1" -gt "$2" ]]
}

# @description Check if timestamp A is before timestamp B
# @arg $1 int First Unix timestamp
# @arg $2 int Second Unix timestamp
# @exitcode 0 ts1 < ts2
# @exitcode 1 ts1 >= ts2
# @exitcode 2 Invalid input (missing or non-integer arguments)
# @example
#   shlib::time_isbefore 1704067200 1704153600 && echo "earlier"
shlib::time_isbefore() {
    if [[ $# -ne 2 ]] || ! [[ "$1" =~ ^-?(0|[1-9][0-9]*)$ && "$2" =~ ^-?(0|[1-9][0-9]*)$ ]]; then
        return 2
    fi
    [[ "$1" -lt "$2" ]]
}

# @description Get current Unix timestamp
# @stdout The current Unix timestamp in seconds
# @exitcode 0 On success
# @example
#   shlib::time_now  # outputs: 1704067200
shlib::time_now() {
    date +%s
}

# @description Get current datetime in ISO 8601 format
# @arg $1 string Optional: "local" for local time; anything else (or omitted) is UTC
# @stdout Current datetime in ISO 8601 format
# @exitcode 0 On success
# @example
#   shlib::time_nowiso         # outputs: 2024-01-01T12:00:00Z
#   shlib::time_nowiso local   # outputs: 2024-01-01T07:00:00-05:00
shlib::time_nowiso() {
    local _shlib_zone="${1:-}"
    if [[ "$_shlib_zone" == "local" ]]; then
        # Pure-bash colon insertion in the timezone offset (no sed fork)
        local _shlib_ts
        _shlib_ts=$(date +%Y-%m-%dT%H:%M:%S%z)
        printf '%s\n' "${_shlib_ts:0:22}:${_shlib_ts:22}"
    else
        date -u +%Y-%m-%dT%H:%M:%SZ
    fi
}

# @description Get current date as YYYY-MM-DD (local time)
# @stdout Current date in YYYY-MM-DD format
# @exitcode 0 On success
# @example
#   shlib::time_today  # outputs: 2024-01-01
shlib::time_today() {
    date +%Y-%m-%d
}

#######################################
# ui
#######################################

# @description Display the 256 color palette
# @stdout The 256 color palette with standard colors, 216 colors, and grayscale
# @exitcode 0 On success
# @example
#   shlib::ui_ansi256palette
shlib::ui_ansi256palette() {
    local i

    printf '\033[1m%s\033[0m\n' "256 Color Palette (\\033[38;5;Nm for FG, \\033[48;5;Nm for BG)"
    echo "Standard Colors (0-15):"
    for i in {0..15}; do
        printf '\033[48;5;%sm %3s \033[0m' "$i" "$i"
        [[ $i -eq 7 ]] && echo
    done
    echo
    echo
    echo "216 Colors (16-231):"
    for i in {16..231}; do
        printf '\033[48;5;%sm %3s \033[0m' "$i" "$i"
        [[ $(((i - 15) % 18)) -eq 0 ]] && echo
    done
    echo
    echo "Grayscale (232-255):"
    for i in {232..255}; do
        printf '\033[48;5;%sm %3s \033[0m' "$i" "$i"
        [[ $(((i - 231) % 12)) -eq 0 ]] && echo
    done
    echo
}

# @description Display 16 background ANSI color codes (40-47, 100-107)
# @stdout A formatted table showing background colors
# @exitcode 0 On success
# @example
#   shlib::ui_ansibgcolors
shlib::ui_ansibgcolors() {
    local fg i

    printf '\033[1m%s\033[0m\n' "Background Colors"
    printf '%-20s %-10s %s\n' "Color" "Code" "Example"
    printf '%s\n' "-----------------------------------------------"
    for i in "${!SHLIB_ANSI_BGCODES[@]}"; do
        # Explicit contrast table: light backgrounds (yellow, cyan, white)
        # get black text; all others get bright white text
        case "${SHLIB_ANSI_BGCODES[$i]}" in
            43 | 46 | 47 | 103 | 106 | 107) fg=30 ;;
            *) fg=97 ;;
        esac
        printf '%-20s %-10s \033[%s;%sm Sample Text \033[0m\n' "${SHLIB_ANSI_COLORNAMES[$i]}" "${SHLIB_ANSI_BGCODES[$i]}" "${SHLIB_ANSI_BGCODES[$i]}" "$fg"
    done
}

# @description Display standard foreground/background color combinations matrix
# @stdout A matrix of standard FG (30-37) x BG (40-47) combinations
# @exitcode 0 On success
# @example
#   shlib::ui_ansicolormatrix
shlib::ui_ansicolormatrix() {
    local i j

    printf '\033[1m%s\033[0m\n' "Foreground / Background Combinations (Standard Colors)"
    printf '%-8s' ""
    for j in "${SHLIB_ANSI_BGCODES[@]:0:8}"; do
        printf ' %-5s' "$j"
    done
    echo
    printf '%s\n' "--------------------------------------------------------"
    for i in "${SHLIB_ANSI_FGCODES[@]:0:8}"; do
        printf '%-8s' "$i"
        for j in "${SHLIB_ANSI_BGCODES[@]:0:8}"; do
            printf ' \033[%s;%sm %-3s \033[0m' "$i" "$j" "Txt"
        done
        echo
    done
}

# @description Display bright foreground/background color combinations matrix
# @stdout A matrix of bright FG (90-97) x BG (100-107) combinations
# @exitcode 0 On success
# @example
#   shlib::ui_ansicolormatrix_bright
shlib::ui_ansicolormatrix_bright() {
    local i j

    printf '\033[1m%s\033[0m\n' "Foreground / Background Combinations (Bright Colors)"
    printf '%-8s' ""
    for j in "${SHLIB_ANSI_BGCODES[@]:8:8}"; do
        printf ' %-5s' "$j"
    done
    echo
    printf '%s\n' "--------------------------------------------------------"
    for i in "${SHLIB_ANSI_FGCODES[@]:8:8}"; do
        printf '%-8s' "$i"
        for j in "${SHLIB_ANSI_BGCODES[@]:8:8}"; do
            printf ' \033[%s;%sm %-3s \033[0m' "$i" "$j" "Txt"
        done
        echo
    done
}

# @description Display 16 foreground ANSI color codes (30-37, 90-97)
# @stdout A formatted table showing foreground colors
# @exitcode 0 On success
# @example
#   shlib::ui_ansifgcolors
shlib::ui_ansifgcolors() {
    local i

    printf '\033[1m%s\033[0m\n' "Foreground Colors"
    printf '%-20s %-10s %s\n' "Color" "Code" "Example"
    printf '%s\n' "-----------------------------------------------"
    for i in "${!SHLIB_ANSI_FGCODES[@]}"; do
        printf '%-20s %-10s \033[%sm%s\033[0m\n' "${SHLIB_ANSI_COLORNAMES[$i]}" "${SHLIB_ANSI_FGCODES[$i]}" "${SHLIB_ANSI_FGCODES[$i]}" "Sample Text"
    done
}

# @description Display ANSI text styles with codes and examples
# @stdout A formatted table showing text styles
# @exitcode 0 On success
# @example
#   shlib::ui_ansistyles
shlib::ui_ansistyles() {
    local i

    printf '\033[1m%s\033[0m\n' "Text Styles"
    printf '%-15s %-10s %s\n' "Style" "Code" "Example"
    printf '%s\n' "---------------------------------------"
    for i in "${!SHLIB_ANSI_STYLECODES[@]}"; do
        printf '%-15s %-10s \033[%sm%s\033[0m\n' "${SHLIB_ANSI_STYLENAMES[$i]}" "${SHLIB_ANSI_STYLECODES[$i]}" "${SHLIB_ANSI_STYLECODES[$i]}" "Sample Text"
    done
}

# @description Prompt user for y/n confirmation
# @arg $1 string The prompt message
# @arg $2 string Optional: default answer "y" or "n" (default: "n")
# @exitcode 0 User confirmed (answered y/yes)
# @exitcode 1 User denied (answered n/no) or default
# @example
#   if shlib::ui_confirm "Delete all files?"; then
#       echo "Deleting..."
#   fi
shlib::ui_confirm() {
    local _shlib_prompt="$1"
    local _shlib_default="${2:-n}"
    local _shlib_reply

    if [[ "$_shlib_default" == "y" ]]; then
        _shlib_prompt="$_shlib_prompt [Y/n] "
    else
        _shlib_prompt="$_shlib_prompt [y/N] "
    fi

    read -r -p "$_shlib_prompt" _shlib_reply

    if [[ -z "$_shlib_reply" ]]; then
        _shlib_reply="$_shlib_default"
    fi

    case "$_shlib_reply" in
        [yY] | [yY][eE][sS])
            return 0
            ;;
        *)
            return 1
            ;;
    esac
}

# @description Print a bold header message to stdout (with newline)
# @arg $@ string The header message to print
# @stdout The message in bold followed by newline
# @exitcode 0 On success
# @example
#   shlib::ui_header "Section Title"
shlib::ui_header() {
    printf '\033[1m%s\033[0m\n' "$*"
}

# @description Print a bold header message to stdout (without newline)
# @arg $@ string The header message to print
# @stdout The message in bold
# @exitcode 0 On success
# @example
#   shlib::ui_headern "Section Title"
shlib::ui_headern() {
    printf '\033[1m%s\033[0m' "$*"
}

# @description Draw a horizontal rule with newline
# @arg $1 string Optional label to display in the middle
# @arg $2 int Width of the rule (default: 40)
# @arg $3 string Character to use (default: ─)
# @stdout A horizontal divider line followed by newline
# @exitcode 0 On success
# @example
#   shlib::ui_hr "Section Title"
shlib::ui_hr() {
    # Self-contained copy of the ui_hrn layout logic (functions are kept
    # copy-paste independent; ui_hrn is the no-newline variant)
    local label="${1:-}"
    local width="${2:-40}"
    local char="${3:-─}"
    local i line=""

    if [[ -z "$label" ]]; then
        # No label, just draw the line
        for ((i = 0; i < width; i++)); do
            line="${line}${char}"
        done
    else
        # Calculate padding for centered label
        local label_len=${#label}
        local padding=$(((width - label_len - 2) / 2))
        local left_pad="" right_pad=""

        for ((i = 0; i < padding; i++)); do
            left_pad="${left_pad}${char}"
        done

        # Account for odd widths
        local right_padding=$((width - padding - label_len - 2))
        for ((i = 0; i < right_padding; i++)); do
            right_pad="${right_pad}${char}"
        done

        line="${left_pad} ${label} ${right_pad}"
    fi

    printf '%s\n' "$line"
}

# @description Draw a horizontal rule/divider line
# @arg $1 string Optional label to display in the middle
# @arg $2 int Width of the rule (default: 40)
# @arg $3 string Character to use (default: ─)
# @stdout A horizontal divider line
# @exitcode 0 On success
# @example
#   shlib::ui_hrn
#   shlib::ui_hrn "Section"
#   shlib::ui_hrn "Title" 60 "="
shlib::ui_hrn() {
    local label="${1:-}"
    local width="${2:-40}"
    local char="${3:-─}"
    local i line=""

    if [[ -z "$label" ]]; then
        # No label, just draw the line
        for ((i = 0; i < width; i++)); do
            line="${line}${char}"
        done
    else
        # Calculate padding for centered label
        local label_len=${#label}
        local padding=$(((width - label_len - 2) / 2))
        local left_pad="" right_pad=""

        for ((i = 0; i < padding; i++)); do
            left_pad="${left_pad}${char}"
        done

        # Account for odd widths
        local right_padding=$((width - padding - label_len - 2))
        for ((i = 0; i < right_padding; i++)); do
            right_pad="${right_pad}${char}"
        done

        line="${left_pad} ${label} ${right_pad}"
    fi

    printf '%s' "$line"
}

# @description Check if stdout is connected to a terminal
# @exitcode 0 stdout is a terminal (tty)
# @exitcode 1 stdout is not a terminal
# @example
#   if shlib::ui_isatty; then
#       echo "Running interactively"
#   fi
shlib::ui_isatty() {
    [[ -t 1 ]]
}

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

# @description Display a progress bar and update it as work progresses
# @arg $1 int The current progress value
# @arg $2 int The total/max value
# @arg $3 string Optional: custom width of the bar (default: 40)
# @stdout The progress bar is redrawn on the same line using \r
# @exitcode 0 On success
# @exitcode 1 On invalid arguments
# @example
#   for i in {1..100}; do
#       shlib::ui_progress "$i" 100
#       sleep 0.05
#   done
#   echo "Done!"
shlib::ui_progress() {
    local _shlib_current="$1"
    local _shlib_total="$2"
    local _shlib_width="${3:-40}"

    if [[ ! "$_shlib_current" =~ ^[0-9]+$ ]] || [[ ! "$_shlib_total" =~ ^[0-9]+$ ]] || [[ "$_shlib_total" -eq 0 ]]; then
        printf 'error: invalid arguments\n' >&2
        return 1
    fi

    local _shlib_percent=$((_shlib_current * 100 / _shlib_total))
    local _shlib_filled=$((_shlib_current * _shlib_width / _shlib_total))
    local _shlib_empty=$((_shlib_width - _shlib_filled))
    local _shlib_bar=""
    local _shlib_i

    for ((_shlib_i = 0; _shlib_i < _shlib_filled; _shlib_i++)); do
        _shlib_bar+="#"
    done
    for ((_shlib_i = 0; _shlib_i < _shlib_empty; _shlib_i++)); do
        _shlib_bar+="-"
    done

    printf '\r[%s] %d%%' "$_shlib_bar" "$_shlib_percent"
    if [[ "$_shlib_current" -ge "$_shlib_total" ]]; then
        printf '\n'
    fi
    return 0
}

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

# @description Check if the terminal supports color output
# @exitcode 0 Terminal supports color
# @exitcode 1 Terminal does not support color
# @example
#   if shlib::ui_supports_color; then
#       shlib::msg_cinfo "This message will be colored"
#   else
#       shlib::msg_info "This message will be plain"
#   fi
shlib::ui_supports_color() {
    # Check NO_COLOR environment variable (https://no-color.org/)
    if [[ -n "${NO_COLOR:-}" ]]; then
        return 1
    fi

    # Check if stdout is a terminal
    if [[ ! -t 1 ]]; then
        return 1
    fi

    # Check TERM is set and not "dumb"
    if [[ -z "${TERM:-}" ]] || [[ "$TERM" == "dumb" ]]; then
        return 1
    fi

    return 0
}
#
########################################################################
#                                                                      #
#  shlib - A library of reusable Bash shell functions                  #
#                                                                      #
#  Usage: source /path/to/shlib/shlib.bash                             #
#  License: MIT                                                        #
#                                                                      #
#  References:                                                         #
#  - https://github.com/waltlenu/shlib                                 #
#  - https://www.gnu.org/software/bash                                 #
#  - https://github.com/bats-core/bats-core                            #
#  - https://github.com/mvdan/sh                                       #
#  - https://www.shellcheck.net                                        #
#                                                                      #
#  ShellCheck Exclusions:                                              #
#  - https://www.shellcheck.net/wiki/SC1087                            #
########################################################################

# End of File
