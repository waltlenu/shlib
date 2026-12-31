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
