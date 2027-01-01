@test "shlib::path_is_writable returns 0 for writable directory" {
    shlib::path_is_writable "/tmp"
}

@test "shlib::path_is_writable returns 1 for nonexistent path" {
    bats_require_minimum_version "1.5.0"
    run ! shlib::path_is_writable "/nonexistent/path/12345"
}
