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
