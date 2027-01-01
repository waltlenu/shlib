@test "shlib::path_is_empty returns 0 for empty file" {
    local tmpfile
    tmpfile=$(mktemp)
    shlib::path_is_empty "$tmpfile"
    rm -f "$tmpfile"
}

@test "shlib::path_is_empty returns 1 for non-empty file" {
    local tmpfile
    tmpfile=$(mktemp)
    echo "content" >"$tmpfile"
    bats_require_minimum_version "1.5.0"
    run ! shlib::path_is_empty "$tmpfile"
    rm -f "$tmpfile"
}

@test "shlib::path_is_empty returns 2 for nonexistent path" {
    bats_require_minimum_version "1.5.0"
    run shlib::path_is_empty "/nonexistent/path/12345"
    [[ "$status" -eq 2 ]]
}

@test "shlib::path_is_empty returns 0 for empty directory" {
    local tmpdir
    tmpdir=$(mktemp -d)
    shlib::path_is_empty "$tmpdir"
    rm -rf "$tmpdir"
}

@test "shlib::path_is_empty returns 1 for directory with a file" {
    local tmpdir
    tmpdir=$(mktemp -d)
    touch "$tmpdir/file"
    bats_require_minimum_version "1.5.0"
    run ! shlib::path_is_empty "$tmpdir"
    rm -rf "$tmpdir"
}

@test "shlib::path_is_empty returns 1 for directory with a subdirectory" {
    local tmpdir
    tmpdir=$(mktemp -d)
    mkdir "$tmpdir/subdir"
    bats_require_minimum_version "1.5.0"
    run ! shlib::path_is_empty "$tmpdir"
    rm -rf "$tmpdir"
}

@test "shlib::path_is_empty returns 1 for directory with hidden file" {
    local tmpdir
    tmpdir=$(mktemp -d)
    touch "$tmpdir/.hidden"
    bats_require_minimum_version "1.5.0"
    run ! shlib::path_is_empty "$tmpdir"
    rm -rf "$tmpdir"
}

@test "shlib::path_is_empty returns 1 for directory with dot-dot file" {
    local tmpdir
    tmpdir=$(mktemp -d)
    touch "$tmpdir/..foo"
    bats_require_minimum_version "1.5.0"
    run ! shlib::path_is_empty "$tmpdir"
    rm -rf "$tmpdir"
}
