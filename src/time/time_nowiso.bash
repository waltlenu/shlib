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
