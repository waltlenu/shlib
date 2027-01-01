@test "shlib::ui_isatty returns proper exit code" {
    # In bats, stdout is typically not a tty, so this should return 1
    bats_require_minimum_version "1.5.0"
    run ! shlib::ui_isatty
}

@test "shlib::ui_isatty function exists and is callable" {
    run shlib::ui_isatty
    # Either 0 or 1 is fine, we just check it doesn't error
    [[ "$status" -eq 0 || "$status" -eq 1 ]]
}
