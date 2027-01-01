@test "shlib::path_is_dir returns 0 for existing directory" {
    shlib::path_is_dir "/tmp"
}

@test "shlib::path_is_dir returns 1 for file" {
    bats_require_minimum_version "1.5.0"
    run ! shlib::path_is_dir "/etc/passwd"
}

@test "shlib::path_is_dir returns 1 for nonexistent path" {
    bats_require_minimum_version "1.5.0"
    run ! shlib::path_is_dir "/nonexistent/path/12345"
}
