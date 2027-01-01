@test "shlib::path_is_file returns 0 for existing file" {
    # Create a temp file
    local tmpfile
    tmpfile=$(mktemp)
    shlib::path_is_file "$tmpfile"
    rm -f "$tmpfile"
}

@test "shlib::path_is_file returns 1 for directory" {
    bats_require_minimum_version "1.5.0"
    run ! shlib::path_is_file "/tmp"
}

@test "shlib::path_is_file returns 1 for nonexistent path" {
    bats_require_minimum_version "1.5.0"
    run ! shlib::path_is_file "/nonexistent/path/12345"
}
