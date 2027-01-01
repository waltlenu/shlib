@test "shlib::path_absolute converts relative to absolute" {
    run shlib::path_absolute "foo/bar"
    [[ "$output" == "$PWD/foo/bar" ]]
}

@test "shlib::path_absolute leaves absolute path unchanged" {
    run shlib::path_absolute "/usr/local/bin"
    [[ "$output" == "/usr/local/bin" ]]
}

@test "shlib::path_absolute resolves dot components" {
    run shlib::path_absolute "./foo"
    [[ "$output" == "$PWD/foo" ]]
}

@test "shlib::path_absolute resolves dotdot components" {
    run shlib::path_absolute "../foo"
    # Result should be parent of PWD + /foo
    local expected
    expected=$(dirname "$PWD")/foo
    [[ "$output" == "$expected" ]]
}

@test "shlib::path_absolute handles root" {
    run shlib::path_absolute "/"
    [[ "$output" == "/" ]]
}

@test "shlib::path_absolute handles empty string" {
    run shlib::path_absolute ""
    [[ "$output" == "$PWD" ]]
}

@test "shlib::path_absolute normalizes duplicate slashes" {
    run shlib::path_absolute "foo//bar"
    [[ "$output" == "$PWD/foo/bar" ]]
}
