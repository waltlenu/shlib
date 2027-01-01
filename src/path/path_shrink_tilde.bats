@test "shlib::path_shrink_tilde shrinks home directory" {
    run shlib::path_shrink_tilde "$HOME"
    # shellcheck disable=SC2088
    [[ "$output" == "~" ]]
}

@test "shlib::path_shrink_tilde shrinks path under home" {
    run shlib::path_shrink_tilde "$HOME/documents"
    # shellcheck disable=SC2088
    [[ "$output" == "~/documents" ]]
}

@test "shlib::path_shrink_tilde leaves non-home path unchanged" {
    run shlib::path_shrink_tilde "/usr/local"
    [[ "$output" == "/usr/local" ]]
}

@test "shlib::path_shrink_tilde leaves relative path unchanged" {
    run shlib::path_shrink_tilde "relative/path"
    [[ "$output" == "relative/path" ]]
}

@test "shlib::path_shrink_tilde handles empty string" {
    run shlib::path_shrink_tilde ""
    [[ "$output" == "" ]]
}
