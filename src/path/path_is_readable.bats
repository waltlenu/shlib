@test "shlib::path_is_readable returns 0 for readable file" {
    shlib::path_is_readable "/etc/passwd"
}

@test "shlib::path_is_readable returns 1 for nonexistent path" {
    bats_require_minimum_version "1.5.0"
    run ! shlib::path_is_readable "/nonexistent/path/12345"
}
