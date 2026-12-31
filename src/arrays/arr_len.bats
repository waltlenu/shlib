@test "shlib::arr_len handles array with spaces in elements" {
    local -a arr=("hello world" "foo bar" "baz")
    run shlib::arr_len arr
    [[ "${output}" == "3" ]]
}

@test "shlib::arr_len handles single element array" {
    local -a arr=("only one")
    run shlib::arr_len arr
    [[ "${output}" == "1" ]]
}

@test "shlib::arr_len returns 0 for empty array" {
    local -a arr=()
    run shlib::arr_len arr
    [[ "${output}" == "0" ]]
}

@test "shlib::arr_len returns correct count" {
    local -a arr=(a b c d e)
    run shlib::arr_len arr
    [[ "${output}" == "5" ]]
}

@test "shlib::arr_len returns 0 for unset array under set -u" {
    local -a arr=()
    unset arr
    run shlib::arr_len arr
    [[ "$status" -eq 0 ]]
    [[ "$output" == "0" ]]
}

@test "shlib::arr_len returns 0 for declared-but-unset array" {
    local -a arr
    run shlib::arr_len arr
    [[ "$status" -eq 0 ]]
    [[ "$output" == "0" ]]
}

@test "shlib::arr_len counts sparse array without element 0" {
    local -a arr=([1]=b [2]=c)
    run shlib::arr_len arr
    [[ "$status" -eq 0 ]]
    [[ "$output" == "2" ]]
}
