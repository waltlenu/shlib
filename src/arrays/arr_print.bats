@test "shlib::arr_print handles empty array" {
    local -a arr=()
    run shlib::arr_print arr
    [[ "${output}" == "" ]]
}

@test "shlib::arr_print handles single element" {
    local -a arr=(only)
    run shlib::arr_print arr
    [[ "${output}" == "only" ]]
}

@test "shlib::arr_print prints each element on new line" {
    local -a arr=(a b c)
    run shlib::arr_print arr
    [[ "${lines[0]}" == "a" ]]
    [[ "${lines[1]}" == "b" ]]
    [[ "${lines[2]}" == "c" ]]
}

@test "shlib::arr_print handles elements with spaces" {
    local -a arr=("hello world" "foo bar")
    run shlib::arr_print arr
    [[ "${lines[0]}" == "hello world" ]]
    [[ "${lines[1]}" == "foo bar" ]]
}

@test "shlib::arr_print prints literal -n element" {
    local -a arr=("-n")
    run shlib::arr_print arr
    [[ "$status" -eq 0 ]]
    [[ "$output" == "-n" ]]
}

@test "shlib::arr_print terminates each element with newline" {
    run bash -c "source '${PROJECT_DIR}/../shlib.bash'; arr=(a b); shlib::arr_print arr; printf 'END'"
    [[ "$output" == $'a\nb\nEND' ]]
}

@test "shlib::arr_print empty array prints nothing at all" {
    run bash -c "source '${PROJECT_DIR}/../shlib.bash'; arr=(); shlib::arr_print arr; printf 'END'"
    [[ "$output" == "END" ]]
}
