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
