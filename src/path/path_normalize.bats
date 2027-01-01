@test "shlib::path_normalize resolves dot" {
    run shlib::path_normalize "/a/./b"
    [[ "$output" == "/a/b" ]]
}

@test "shlib::path_normalize resolves dotdot" {
    run shlib::path_normalize "/a/b/../c"
    [[ "$output" == "/a/c" ]]
}

@test "shlib::path_normalize resolves duplicate slashes" {
    run shlib::path_normalize "/a//b"
    [[ "$output" == "/a/b" ]]
}

@test "shlib::path_normalize handles relative path" {
    run shlib::path_normalize "a/./b/../c"
    [[ "$output" == "a/c" ]]
}

@test "shlib::path_normalize handles root" {
    run shlib::path_normalize "/"
    [[ "$output" == "/" ]]
}

@test "shlib::path_normalize handles dot at root" {
    run shlib::path_normalize "/./"
    [[ "$output" == "/" ]]
}

@test "shlib::path_normalize handles dotdot at root" {
    run shlib::path_normalize "/.."
    [[ "$output" == "/" ]]
}

@test "shlib::path_normalize handles relative dotdot" {
    run shlib::path_normalize "../a"
    [[ "$output" == "../a" ]]
}

@test "shlib::path_normalize handles multiple dotdot" {
    run shlib::path_normalize "/a/b/../../c"
    [[ "$output" == "/c" ]]
}

@test "shlib::path_normalize handles empty path" {
    run shlib::path_normalize ""
    [[ "$output" == "" ]]
}

@test "shlib::path_normalize handles trailing slash" {
    run shlib::path_normalize "/a/b/"
    [[ "$output" == "/a/b" ]]
}

@test "shlib::path_normalize keeps consecutive dotdot in relative path" {
    run shlib::path_normalize "../.."
    [[ "$output" == "../.." ]]
}

@test "shlib::path_normalize keeps dotdot after popping" {
    run shlib::path_normalize "a/../../b"
    [[ "$output" == "../b" ]]
}

@test "shlib::path_normalize handles dotdot after dotdot then dir" {
    run shlib::path_normalize "../../a"
    [[ "$output" == "../../a" ]]
}

@test "shlib::path_normalize absolute path with excessive dotdot" {
    run shlib::path_normalize "/../../a"
    [[ "$output" == "/a" ]]
}
