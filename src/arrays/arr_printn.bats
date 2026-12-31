@test "shlib::arr_printn handles empty array" {
    local -a arr=()
    run shlib::arr_printn arr
    [[ "${output}" == "" ]]
}

@test "shlib::arr_printn handles single element" {
    local -a arr=(only)
    run shlib::arr_printn arr
    [[ "${output}" == "only" ]]
}

@test "shlib::arr_printn with comma separator" {
    local -a arr=(a b c)
    run shlib::arr_printn arr ","
    [[ "${output}" == "a,b,c" ]]
}

@test "shlib::arr_printn with default separator" {
    local -a arr=(a b c)
    run shlib::arr_printn arr
    [[ "${output}" == "a b c" ]]
}

@test "shlib::arr_printn with elements containing the separator" {
    local -a arr=("a,b" "c,d")
    run shlib::arr_printn arr ","
    # The separator is embedded in elements, output includes them
    [[ "${output}" == "a,b,c,d" ]]
}

@test "shlib::arr_printn with empty string separator defaults to space" {
    # Note: arr_printn uses ${2:- } which defaults empty to space
    local -a arr=(a b c)
    run shlib::arr_printn arr ""
    [[ "${output}" == "a b c" ]]
}

@test "shlib::arr_printn with multi-char separator" {
    local -a arr=(a b c)
    run shlib::arr_printn arr " | "
    [[ "${output}" == "a | b | c" ]]
}

@test "shlib::arr_printn does not emit trailing newline" {
    run bash -c "source '${PROJECT_DIR}/../shlib.bash'; arr=(a b); shlib::arr_printn arr; printf 'END'"
    [[ "$output" == "a bEND" ]]
}
