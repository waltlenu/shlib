@test "shlib::kv_delete handles missing key" {
    declare -A kv
    kv[host]="localhost"
    shlib::kv_delete kv "missing"
    [[ "${kv[host]}" == "localhost" ]]
}

@test "shlib::kv_delete on empty array" {
    declare -A kv=()
    shlib::kv_delete kv "key"
    [[ ${#kv[@]} -eq 0 ]]
}

@test "shlib::kv_delete removes a key" {
    declare -A kv
    kv[host]="localhost"
    kv[port]="8080"
    shlib::kv_delete kv "host"
    [[ -z "${kv[host]+exists}" ]]
    [[ "${kv[port]}" == "8080" ]]
}

@test "shlib::kv_delete handles keys with spaces and glob characters" {
    declare -A kv
    kv["my key"]="value"
    kv["a*b"]="other"
    kv[normal]="x"
    shlib::kv_delete kv "my key"
    shlib::kv_delete kv "a*b"
    [[ ${#kv[@]} -eq 1 ]]
    [[ "${kv[normal]}" == "x" ]]
}
