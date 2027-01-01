@test "shlib::path_expand_tilde expands bare tilde" {
    run shlib::path_expand_tilde "~"
    [[ "$output" == "$HOME" ]]
}

@test "shlib::path_expand_tilde expands tilde with path" {
    # shellcheck disable=SC2088
    run shlib::path_expand_tilde "~/documents"
    [[ "$output" == "$HOME/documents" ]]
}

@test "shlib::path_expand_tilde leaves non-tilde path unchanged" {
    run shlib::path_expand_tilde "/usr/local"
    [[ "$output" == "/usr/local" ]]
}

@test "shlib::path_expand_tilde leaves relative path unchanged" {
    run shlib::path_expand_tilde "relative/path"
    [[ "$output" == "relative/path" ]]
}

@test "shlib::path_expand_tilde handles tilde in middle" {
    # shellcheck disable=SC2088
    run shlib::path_expand_tilde "/home/user/~/file"
    # shellcheck disable=SC2088
    [[ "$output" == "/home/user/~/file" ]]
}

@test "shlib::path_expand_tilde handles empty string" {
    run shlib::path_expand_tilde ""
    [[ "$output" == "" ]]
}
