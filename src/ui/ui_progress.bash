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
