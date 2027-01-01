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
