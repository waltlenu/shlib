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
