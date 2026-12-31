@test "shlib::kv_print handles empty array" {
    declare -A kv
    run shlib::kv_print kv
    [[ "${output}" == "" ]]
}

@test "shlib::kv_print prints one pair per line" {
    declare -A kv
    kv[host]="localhost"
    kv[port]="8080"
    run shlib::kv_print kv
    [[ "${#lines[@]}" -eq 2 ]]
}

@test "shlib::kv_print with custom separator" {
    declare -A kv
    kv[host]="localhost"
    run shlib::kv_print kv ":"
    [[ "${output}" == "host:localhost" ]]
}

@test "shlib::kv_print with default separator" {
    declare -A kv
    kv[host]="localhost"
    run shlib::kv_print kv
    [[ "${output}" == "host=localhost" ]]
}
