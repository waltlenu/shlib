@test "shlib::path_join joins with slash" {
    run shlib::path_join "a" "b" "c"
    [[ "$output" == "a/b/c" ]]
}

@test "shlib::path_join handles absolute first component" {
    run shlib::path_join "/usr" "local" "bin"
    [[ "$output" == "/usr/local/bin" ]]
}

@test "shlib::path_join handles trailing slash" {
    run shlib::path_join "a/" "b"
    [[ "$output" == "a/b" ]]
}

@test "shlib::path_join handles leading slash on subsequent components" {
    run shlib::path_join "a" "/b" "/c"
    [[ "$output" == "a/b/c" ]]
}

@test "shlib::path_join handles single component" {
    run shlib::path_join "/home"
    [[ "$output" == "/home" ]]
}

@test "shlib::path_join handles no components" {
    run shlib::path_join
    [[ "$output" == "" ]]
}

@test "shlib::path_join handles empty components" {
    run shlib::path_join "a" "" "b"
    [[ "$output" == "a/b" ]]
}
