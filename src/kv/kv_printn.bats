@test "shlib::kv_printn handles empty array" {
    declare -A kv
    run shlib::kv_printn kv
    [[ "${output}" == "" ]]
}

@test "shlib::kv_printn handles multiple entries" {
    declare -A kv
    kv[a]="1"
    kv[b]="2"
    run shlib::kv_printn kv "=" ", "
    # Output contains both, order may vary
    [[ "${output}" == *"a=1"* ]]
    [[ "${output}" == *"b=2"* ]]
}

@test "shlib::kv_printn with custom separators" {
    declare -A kv
    kv[host]="localhost"
    run shlib::kv_printn kv ":" ", "
    [[ "${output}" == "host:localhost" ]]
}

@test "shlib::kv_printn with default separators" {
    declare -A kv
    kv[host]="localhost"
    run shlib::kv_printn kv
    [[ "${output}" == "host=localhost" ]]
}

@test "shlib::kv_printn does not emit trailing newline" {
    run bash -c "source '${PROJECT_DIR}/../shlib.bash'; declare -A kv; kv[host]=localhost; shlib::kv_printn kv; printf 'END'"
    [[ "$output" == "host=localhostEND" ]]
}
