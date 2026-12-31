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
