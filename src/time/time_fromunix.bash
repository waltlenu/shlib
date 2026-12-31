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
